import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/firestore_paths.dart';
import '../../../core/utils/arabic_normalizer.dart';
import '../../../core/utils/link_code_generator.dart';
import '../../../core/utils/school_grades.dart';
import '../../centers/models/user_centers.dart';
import '../../students/models/student.dart';
import '../models/invite_code.dart';
import '../models/linked_student.dart';
import '../models/student_link.dart';

/// ربط حسابات الطالب وولي الأمر بالطلاب.
///
/// * الربط Batch واحد: استهلاك الكود + إنشاء/تفعيل `studentLinks` + عدّادات
///   `linkedUsers` و`guardianCounts` (الـ Rules بتتحقق من الأربعة مع بعض).
/// * فك الربط Batch واحد: status = unlinked + إنقاص العدّادات. نفس الدالة
///   بيستخدمها الأدمن لفك ربط أي حساب (الـ Rules بتسمح له).
/// * الـ Rules هي الحكم: رفضها بيتحوّل لرسالة مفهومة.
class LinkingRepository {
  LinkingRepository(
    this._auth,
    this._db, {
    DateTime Function()? now,
    String Function()? generateCode,
  })  : _now = now ?? DateTime.now,
        _generateCode = generateCode ?? (() => LinkCodeGenerator.generate());

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final DateTime Function() _now;
  final String Function() _generateCode;

  static const Duration timeout = Duration(seconds: 20);
  static const int maxCodeAttempts = 5;

  /// بيربط الحساب الحالي بالطالب اللي في الكود. [expected] نوع الحساب (طالب/ولي أمر).
  /// [grade] صف الطالب من قايمة الصفوف: مطلوب لما الكود فاضي (الطالب بيسجّل
  /// نفسه)، ومتجاهل لو الكود لطالب موجود.
  Future<void> redeem(
    String raw, {
    required LinkKind expected,
    String grade = '',
  }) {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final id = LinkCodeGenerator.normalize(raw);
      if (!LinkCodeGenerator.isWellFormed(id)) {
        throw const Failure.validation(
          'الكود غير صحيح. الكود 8 رموز من حروف وأرقام.',
        );
      }

      final codeRef = _db.doc(FirestorePaths.inviteCode(id));
      final codeSnap = await codeRef
          .get(const GetOptions(source: Source.server))
          .timeout(timeout);
      final data = codeSnap.data();
      if (data == null) {
        throw const Failure.notFound(message: 'الكود غير موجود. تأكد منه.');
      }
      final InviteCode code;
      try {
        code = InviteCode.fromMap(codeSnap.id, data);
      } on FormatException {
        throw const Failure.unknown();
      }

      final wanted = expected == LinkKind.student
          ? InviteKind.student
          : InviteKind.guardian;
      if (code.kind != wanted) {
        throw Failure.validation(
          expected == LinkKind.student
              ? 'ده مش كود طالب. اطلب من السنتر كود ربط للطالب.'
              : 'ده مش كود ولي أمر. اطلب من السنتر كود ربط لولي الأمر.',
        );
      }
      switch (code.statusAt(_now())) {
        case InviteCodeStatus.used:
          throw const Failure.validation('الكود ده اتستخدم قبل كده.');
        case InviteCodeStatus.expired:
          throw const Failure.validation('الكود انتهت صلاحيته. اطلب كود جديد.');
        case InviteCodeStatus.valid:
          break;
      }
      // كود ولي الأمر بيستهدف طالب موجود. كود الطالب فاضي: سجل الطالب نفسه
      // هو اللي بيتعمل هنا، و id السجل = الكود.
      final isGuardian = expected == LinkKind.guardian;
      final studentId = isGuardian ? code.studentId : code.id;
      final studentNo = code.studentNo;
      if (studentId == null) throw const Failure.unknown();
      if (!isGuardian && studentNo == null) throw const Failure.unknown();

      final userRef = _db.doc(FirestorePaths.user(uid));
      final userSnap = await userRef.get().timeout(timeout);
      final userData = userSnap.data() ?? const <String, dynamic>{};

      final selfStudent = isGuardian
          ? null
          : _selfEnrolledStudent(
              uid: uid,
              code: code,
              studentId: studentId,
              studentNo: studentNo!,
              name: (userData['name'] as String?) ?? '',
              phone: (userData['phone'] as String?) ?? '',
              grade: grade,
            );

      final linkRef = _db.doc(
        FirestorePaths.studentLink(code.centerId, uid, studentId),
      );
      final existing = await linkRef.get().timeout(timeout);

      final batch = _db.batch();
      batch.update(codeRef, <String, dynamic>{'usedBy': uid});

      if (selfStudent != null) {
        batch.set(
          _db.doc(FirestorePaths.student(code.centerId, studentId)),
          selfStudent.toCreateMap(),
        );
      }

      final existingData = existing.data();
      if (existingData != null) {
        final StudentLink current;
        try {
          current = StudentLink.fromMap(existing.id, existingData);
        } on FormatException {
          throw const Failure.unknown();
        }
        if (current.isActive) {
          throw const Failure.alreadyExists(
            message: 'حسابك مربوط بالطالب ده بالفعل.',
          );
        }
        // إعادة ربط بعد فك: نفس الـ id، بكود جديد.
        batch.update(linkRef, <String, dynamic>{
          'status': LinkStatus.active.wire,
          'inviteCode': id,
          if (isGuardian) 'relation': code.relation,
          ...StudentLink.contactFields(
            name: userData['name'] as String?,
            phone: userData['phone'] as String?,
          ),
        });
      } else {
        final StudentLink link;
        try {
          link = StudentLink.create(
            centerId: code.centerId,
            uid: uid,
            studentId: studentId,
            kind: expected,
            relation: isGuardian ? code.relation : null,
            inviteCode: id,
            userName: userData['name'] as String?,
            userPhone: userData['phone'] as String?,
          );
        } on ArgumentError {
          throw const Failure.validation('بيانات الكود ناقصة. اطلب كود جديد.');
        }
        batch.set(linkRef, link.toCreateMap());
      }

      batch.set(
        _db.doc(FirestorePaths.linkedUser(code.centerId, uid)),
        <String, dynamic>{'count': FieldValue.increment(1), 'sid': studentId},
        SetOptions(merge: true),
      );
      if (isGuardian) {
        batch.set(
          _db.doc(FirestorePaths.guardianCount(code.centerId, studentId)),
          <String, dynamic>{'count': FieldValue.increment(1)},
          SetOptions(merge: true),
        );
      }
      // الحساب ممكن يكون في أكتر من سنتر: بنضيف السنتر الجديد للقايمة وبيبقى
      // هو الحالي، وسناتر الحساب القديمة بتفضل.
      batch.update(userRef, <String, dynamic>{
        'centerId': code.centerId,
        'centerIds': FieldValue.arrayUnion(<String>[
          ...userCenterIds(userData),
          code.centerId,
        ]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      try {
        await batch.commit().timeout(timeout);
      } on FirebaseException catch (e) {
        if (e.code == 'permission-denied') {
          throw Failure.validation(
            isGuardian
                ? 'تعذّر الربط. ممكن الطالب وصل لـ ${InviteCode.maxGuardiansPerStudent} '
                    'أولياء أمور، أو الكود اتستخدم.'
                : 'تعذّر الربط. ممكن الكود اتستخدم.',
            code: e.code,
          );
        }
        rethrow;
      }
    });
  }

  /// الطلاب المربوطين (ربط نشط) بالحساب الحالي في كل سناتره. طلاب السنتر
  /// الحالي أولًا (شاشة الطالب بتعرض أول واحد)، ومرتبين بالرقم جوه كل سنتر.
  Future<List<LinkedStudent>> loadMyStudents() {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final userSnap =
          await _db.doc(FirestorePaths.user(uid)).get().timeout(timeout);
      final centerIds = userCenterIds(userSnap.data());
      if (centerIds.isEmpty) return const <LinkedStudent>[];

      final perCenter = await Future.wait(
        centerIds.map((centerId) => _loadCenterStudents(uid, centerId)),
      );
      return <LinkedStudent>[for (final list in perCenter) ...list];
    });
  }

  Future<List<LinkedStudent>> _loadCenterStudents(
    String uid,
    String centerId,
  ) async {
    final snap = await _db
        .collection(FirestorePaths.studentLinks(centerId))
        .where('uid', isEqualTo: uid)
        .get(const GetOptions(source: Source.server))
        .timeout(timeout);

    final links = <StudentLink>[];
    for (final doc in snap.docs) {
      try {
        final link = StudentLink.fromMap(doc.id, doc.data());
        if (link.isActive) links.add(link);
      } on FormatException {
        continue; // مستند تالف: بنتخطاه
      }
    }

    final loaded = await Future.wait(
      links.map((link) async {
        final s = await _db
            .doc(FirestorePaths.student(centerId, link.studentId))
            .get()
            .timeout(timeout);
        final data = s.data();
        if (data == null) return null;
        try {
          return LinkedStudent(link: link, student: Student.fromMap(s.id, data));
        } on FormatException {
          return null;
        }
      }),
    );
    return loaded.whereType<LinkedStudent>().toList()
      ..sort((a, b) => a.student.studentNo.compareTo(b.student.studentNo));
  }

  /// (أدمن) كل الحسابات المربوطة (ربط نشط) بالطالب ده: حساب الطالب الأول
  /// وبعده أولياء الأمور بترتيب وقت الربط.
  ///
  /// الـ Rules بتسمح للأدمن بس يعمل list على studentLinks بالشكل ده.
  Future<List<StudentLink>> loadLinksForStudent(Student student) {
    return ErrorMapper.guard(() async {
      _requireUid();
      final snap = await _db
          .collection(FirestorePaths.studentLinks(student.centerId))
          .where('studentId', isEqualTo: student.id)
          .get(const GetOptions(source: Source.server))
          .timeout(timeout);

      final out = <StudentLink>[];
      for (final doc in snap.docs) {
        try {
          final link = StudentLink.fromMap(doc.id, doc.data());
          if (link.isActive) out.add(link);
        } on FormatException {
          continue; // مستند تالف: بنتخطاه
        }
      }
      out.sort(_compareLinksForAdmin);
      return out;
    });
  }

  /// حساب الطالب قبل أولياء الأمور، وبعدين الأقدم ربطًا (اللي لسه مفيش وقت
  /// ليه بيروح الآخر)، وآخر حاجة الـ id عشان الترتيب يبقى ثابت.
  static int _compareLinksForAdmin(StudentLink a, StudentLink b) {
    if (a.kind != b.kind) return a.kind == LinkKind.student ? -1 : 1;
    final ta = a.createdAt;
    final tb = b.createdAt;
    if (ta != null && tb != null) {
      final c = ta.compareTo(tb);
      if (c != 0) return c;
    } else if (ta != null) {
      return -1;
    } else if (tb != null) {
      return 1;
    }
    return a.id.compareTo(b.id);
  }

  /// فك الربط (ولي الأمر أو الطالب لنفسه، أو الأدمن لأي حساب).
  Future<void> unlink(StudentLink link) {
    return ErrorMapper.guard(() async {
      _requireUid();
      final batch = _db.batch();
      batch.update(
        _db.doc(
          FirestorePaths.studentLink(link.centerId, link.uid, link.studentId),
        ),
        StudentLink.toUnlinkMap(),
      );
      batch.set(
        _db.doc(FirestorePaths.linkedUser(link.centerId, link.uid)),
        <String, dynamic>{
          'count': FieldValue.increment(-1),
          'sid': link.studentId,
        },
        SetOptions(merge: true),
      );
      if (link.kind == LinkKind.guardian) {
        batch.set(
          _db.doc(FirestorePaths.guardianCount(link.centerId, link.studentId)),
          <String, dynamic>{'count': FieldValue.increment(-1)},
          SetOptions(merge: true),
        );
      }
      await batch.commit().timeout(timeout);
      await _dropCenterIfUnlinked(link);
    });
  }

  /// بعد فك ربط حسابي: لو مفضلش ربط نشط في السنتر ده، بنشيله من سناتر الحساب
  /// (ولو كان هو الحالي، بنحوّل الحالي لسنتر تاني من اللي فاضلين). تنظيف بس،
  /// فلو فشل مبنوقفش فك الربط (السنتر الزيادة مبيضرش، والاختيار بيتجاهله).
  Future<void> _dropCenterIfUnlinked(StudentLink link) async {
    if (link.uid != _auth.currentUser?.uid) return;
    try {
      final remaining = await _db
          .collection(FirestorePaths.studentLinks(link.centerId))
          .where('uid', isEqualTo: link.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(timeout);
      final stillLinked = remaining.docs.any(
        (d) => d.data()['status'] == LinkStatus.active.wire,
      );
      if (stillLinked) return;
      final userRef = _db.doc(FirestorePaths.user(link.uid));
      final data = (await userRef.get().timeout(timeout)).data();
      final left = userCenterIds(data)..remove(link.centerId);
      await userRef.update(<String, dynamic>{
        'centerIds': FieldValue.arrayRemove(<String>[link.centerId]),
        if (data?['centerId'] == link.centerId && left.isNotEmpty)
          'centerId': left.first,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(timeout);
    } on FirebaseException {
      return;
    }
  }

  /// (أدمن) كود طالب فاضي: بيحجز رقم الطالب في نفس العملية اللي بيكتب فيها
  /// الكود (العدّاد + الكود مع بعض)، فالرقم مبيتكررش.
  Future<InviteCode> issueStudentCode() {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final userSnap =
          await _db.doc(FirestorePaths.user(uid)).get().timeout(timeout);
      final centerId = userSnap.data()?['centerId'];
      if (centerId is! String) {
        throw const Failure.permission(message: 'حسابك مش مربوط بسنتر.');
      }
      final counterRef = _db.doc(FirestorePaths.studentCounter(centerId));
      for (var attempt = 0; attempt < maxCodeAttempts; attempt++) {
        final id = _generateCode();
        final ref = _db.doc(FirestorePaths.inviteCode(id));
        final invite = await _db.runTransaction<InviteCode?>((tx) async {
          final taken = await tx.get(ref);
          if (taken.exists) return null; // الكود وقع قبل كده: جرّب واحد تاني
          final counterSnap = await tx.get(counterRef);
          final raw = counterSnap.data()?['next'];
          final next = raw is int && raw >= 1 ? raw : 1;
          final code = InviteCode.student(
            id: id,
            centerId: centerId,
            createdBy: uid,
            studentNo: next,
            now: _now(),
          );
          tx.set(ref, code.toCreateMap());
          tx.set(counterRef, <String, dynamic>{'next': next + 1});
          return code;
        }).timeout(timeout);
        if (invite != null) return invite;
      }
      throw const Failure.unknown();
    });
  }

  /// (أدمن) كود ولي أمر لطالب موجود، بصلة القرابة.
  Future<InviteCode> issueGuardianCode(Student student, String relation) {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final rel = relation.trim();
      if (rel.isEmpty) throw const Failure.validation('اختار صلة القرابة.');
      for (var attempt = 0; attempt < maxCodeAttempts; attempt++) {
        final id = _generateCode();
        final ref = _db.doc(FirestorePaths.inviteCode(id));
        final existing = await ref.get(const GetOptions(source: Source.server));
        if (existing.exists) continue;
        final invite = InviteCode.guardian(
          id: id,
          centerId: student.centerId,
          createdBy: uid,
          studentId: student.id,
          relation: rel,
          now: _now(),
        );
        await ref.set(invite.toCreateMap()).timeout(timeout);
        return invite;
      }
      throw const Failure.unknown();
    });
  }

  /// سجل الطالب اللي بيتعمل بكود فاضي: الاسم والموبايل من الحساب، والصف اللي
  /// اختاره، والمجموعات فاضية (بيدخلها بنفسه بعد كده).
  Student _selfEnrolledStudent({
    required String uid,
    required InviteCode code,
    required String studentId,
    required int studentNo,
    required String name,
    required String phone,
    required String grade,
  }) {
    if (!SchoolGrades.isValid(grade)) {
      throw const Failure.validation('اختر صفك الدراسي.');
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const Failure.validation(
        'حسابك من غير اسم. كمّل بيانات حسابك الأول وبعدين استخدم الكود.',
      );
    }
    try {
      return Student.create(
        id: studentId,
        centerId: code.centerId,
        studentNo: studentNo,
        fullName: trimmed,
        searchKey: buildSearchKey(trimmed),
        phone: phone,
        grade: grade,
        createdBy: uid,
        inviteCode: code.id,
      );
    } on ArgumentError {
      throw const Failure.validation('بيانات الكود ناقصة. اطلب كود جديد.');
    }
  }

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure.permission();
    return uid;
  }
}
