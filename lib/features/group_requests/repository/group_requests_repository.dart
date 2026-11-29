import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/firestore_paths.dart';
import '../../groups/models/group.dart';
import '../../groups/repository/groups_repository.dart';
import '../../students/models/student.dart';
import '../models/group_request.dart';

/// طلبات التسجيل في المجموعات (بند 7).
///
/// * الطالب/ولي الأمر المربوط: يطلب تسجيل في مجموعة من مجموعات صفه، ويلغي
///   طلبه المعلّق، ويشوف حالة طلباته.
/// * الأدمن: يشوف المعلّق ويقبل (تسجيل فعلي) أو يرفض.
/// * الـ Rules هي الحكم. كل الأخطاء بتتحول لـ [Failure] عربي.
/// * القبول بيكتب الطلب + `student.groupIds` + `group.studentIds` في Batch
///   واحد، والـ Rules بترفض القبول لو التسجيل مش في نفس الـ Batch.
class GroupRequestsRepository {
  GroupRequestsRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const Duration timeout = Duration(seconds: 20);

  // ------------------------- الأدمن -------------------------

  /// الطلبات المعلّقة في سنتر الأدمن، الأقدم الأول.
  Future<List<GroupRequest>> loadPending() {
    return ErrorMapper.guard(() async {
      final centerId = await _myCenterId(_requireUid());
      final snap = await _db
          .collection(FirestorePaths.groupRequests(centerId))
          .where('status', isEqualTo: GroupRequestStatus.pending.wire)
          .get()
          .timeout(timeout);
      final out = _parse(snap.docs);
      out.sort(_byCreatedAt);
      return out;
    });
  }

  /// بيقبل الطلب ويسجّل الطالب في المجموعة (Batch واحد).
  /// السعة تحذير في الواجهة بس، زي التسجيل اليدوي.
  Future<void> approve(GroupRequest request) {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final studentRef =
          _db.doc(FirestorePaths.student(request.centerId, request.studentId));
      final groupRef =
          _db.doc(FirestorePaths.group(request.centerId, request.groupId));
      final snaps = await Future.wait([
        studentRef.get(),
        groupRef.get(),
      ]).timeout(timeout);
      final studentData = snaps[0].data();
      final groupData = snaps[1].data();
      if (studentData == null || groupData == null) {
        throw const Failure.notFound(
          message: 'الطالب أو المجموعة لم تعد موجودة.',
        );
      }
      final Student student;
      final Group group;
      try {
        student = Student.fromMap(snaps[0].id, studentData);
        group = Group.fromMap(snaps[1].id, groupData);
      } on FormatException {
        throw const Failure.unknown();
      }
      if (group.isArchived) {
        throw const Failure.validation('المجموعة مؤرشفة.');
      }
      if (student.isArchived) {
        throw const Failure.validation('الطالب مؤرشف.');
      }
      if (!student.groupIds.contains(group.id) &&
          student.groupIds.length >= GroupsRepository.maxGroupsPerStudent) {
        throw const Failure.validation(
          'الطالب مسجل في الحد الأقصى من المجموعات '
          '(${GroupsRepository.maxGroupsPerStudent}). '
          'ألغِ تسجيله من مجموعة قبل قبول الطلب.',
        );
      }
      final batch = _db.batch()
        ..update(_requestRef(request), <String, dynamic>{
          'status': GroupRequestStatus.approved.wire,
          'decidedBy': uid,
          'decidedAt': FieldValue.serverTimestamp(),
        })
        ..update(studentRef, <String, dynamic>{
          'groupIds': FieldValue.arrayUnion(<String>[group.id]),
        })
        ..update(groupRef, <String, dynamic>{
          'studentIds': FieldValue.arrayUnion(<String>[student.id]),
        });
      await batch.commit().timeout(timeout);
    });
  }

  /// بيرفض الطلب (من غير تسجيل).
  Future<void> reject(GroupRequest request) {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      await _requestRef(request)
          .update(<String, dynamic>{
            'status': GroupRequestStatus.rejected.wire,
            'decidedBy': uid,
            'decidedAt': FieldValue.serverTimestamp(),
          })
          .timeout(timeout);
    });
  }

  // ------------------- الطالب / ولي الأمر -------------------

  /// كل طلبات الطالب (أي حالة)، الأحدث الأول.
  Future<List<GroupRequest>> loadForStudent(Student student) {
    return ErrorMapper.guard(() async {
      final snap = await _db
          .collection(FirestorePaths.groupRequests(student.centerId))
          .where('studentId', isEqualTo: student.id)
          .get()
          .timeout(timeout);
      final out = _parse(snap.docs);
      out.sort((a, b) => _byCreatedAt(b, a));
      return out;
    });
  }

  /// المجموعات اللي الطالب يقدر يطلب التسجيل فيها: نشطة، من نفس صفه،
  /// ومش مسجّل فيها. (نفس شروط الـ Rules، فمفيش طلب هيترفض بسبب الصف.)
  Future<List<Group>> loadAvailableGroups(Student student) {
    return ErrorMapper.guard(() async {
      if (student.grade.trim().isEmpty) return const <Group>[];
      final snap = await _db
          .collection(FirestorePaths.groups(student.centerId))
          .get()
          .timeout(timeout);
      final out = <Group>[];
      for (final doc in snap.docs) {
        try {
          final g = Group.fromMap(doc.id, doc.data());
          if (!g.isArchived &&
              g.grade == student.grade &&
              !student.groupIds.contains(g.id)) {
            out.add(g);
          }
        } on FormatException {
          continue; // مستند تالف: بنتخطاه
        }
      }
      out.sort((a, b) => a.name.compareTo(b.name));
      return out;
    });
  }

  /// بيبعت طلب تسجيل. لو فيه طلب قديم (مرفوض/ملغي/مقبول قبل كده) بيتكتب
  /// فوقه. Transaction عشان يفشل فورًا لو أوفلاين.
  Future<void> request(Student student, Group group) {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      if (student.isArchived) {
        throw const Failure.validation('الطالب مؤرشف.');
      }
      if (group.isArchived) {
        throw const Failure.validation('المجموعة مؤرشفة.');
      }
      if (student.grade.trim().isEmpty) {
        throw const Failure.validation(
          'الصف الدراسي للطالب غير محدد. حدده من ملفك أولًا.',
        );
      }
      if (group.grade != student.grade) {
        throw const Failure.validation('المجموعة ليست من صف الطالب.');
      }
      if (student.groupIds.contains(group.id)) {
        throw const Failure.validation('الطالب مسجل في هذه المجموعة بالفعل.');
      }
      final req = GroupRequest(
        studentId: student.id,
        groupId: group.id,
        centerId: student.centerId,
        studentName: student.fullName,
        groupName: group.name,
        requestedBy: uid,
        status: GroupRequestStatus.pending,
      );
      final ref = _requestRef(req);
      await _db.runTransaction<void>((tx) async {
        tx.set(ref, req.toCreateMap());
      }).timeout(timeout);
    });
  }

  /// بيلغي طلب معلّق.
  Future<void> cancel(GroupRequest request) {
    return ErrorMapper.guard(() async {
      _requireUid();
      await _requestRef(request)
          .update(<String, dynamic>{
            'status': GroupRequestStatus.cancelled.wire,
          })
          .timeout(timeout);
    });
  }

  // ------------------------------------------------------------------

  List<GroupRequest> _parse(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final out = <GroupRequest>[];
    for (final doc in docs) {
      try {
        out.add(GroupRequest.fromMap(doc.data()));
      } on FormatException {
        continue; // مستند تالف: بنتخطاه
      }
    }
    return out;
  }

  /// الأقدم الأول. الوقت الفاضي (لسه مش متزامن) في الآخر.
  static int _byCreatedAt(GroupRequest a, GroupRequest b) {
    final x = a.createdAt;
    final y = b.createdAt;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return x.compareTo(y);
  }

  DocumentReference<Map<String, dynamic>> _requestRef(GroupRequest r) =>
      _db.doc(FirestorePaths.groupRequest(r.centerId, r.studentId, r.groupId));

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure.permission();
    return uid;
  }

  Future<String> _myCenterId(String uid) async {
    final userSnap = await _db.doc(FirestorePaths.user(uid)).get();
    final centerId = userSnap.data()?['centerId'];
    if (centerId is! String) {
      throw const Failure.notFound(message: 'أنت غير مرتبط بسنتر.');
    }
    return centerId;
  }
}
