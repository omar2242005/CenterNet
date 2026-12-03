import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/firestore_paths.dart';
import '../../../core/utils/arabic_normalizer.dart';
import '../../centers/models/user_centers.dart';
import '../../linking/models/student_link.dart';
import '../models/account_type.dart';
import '../models/app_user.dart';

/// كل كلام Firebase Auth و`users/{uid}`. أي استثناء بيتحوّل لـ [Failure]
/// برسالة عربية جوه الدوال دي، فالـ Cubit والشاشة مبيشوفوش Firebase.
class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// المستخدم الحالي (متزامن). null = مفيش تسجيل دخول.
  User? get currentUser => _auth.currentUser;

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  Future<void> signIn({required String email, required String password}) {
    return ErrorMapper.guard(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    });
  }

  /// إنشاء حساب: Auth ثم `users/{uid}` ثم إيميل التحقق.
  /// لو كتابة `users/{uid}` فشلت بنمسح حساب Auth الجديد (best effort)
  /// عشان مفيش حساب من غير مستند.
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required AccountType accountType,
  }) {
    return ErrorMapper.guard(() async {
      await _auth.setLanguageCode('ar');
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) throw const Failure.unknown();

      try {
        await _db
            .doc(FirestorePaths.user(user.uid))
            .set(
              AppUser.toCreateMap(
                uid: user.uid,
                name: name,
                email: email,
                phone: phone,
                accountType: accountType,
              ),
            );
      } catch (_) {
        try {
          await user.delete();
        } catch (_) {
          // لو المسح فشل، المستخدم هيسجّل دخول وهنكمل له مستنده لاحقًا.
        }
        rethrow;
      }

      try {
        await user.sendEmailVerification();
      } catch (_) {
        // مش حرج: الشاشة التالية فيها زر "إعادة إرسال".
      }
    });
  }

  Future<void> sendPasswordReset(String email) {
    return ErrorMapper.guard(() async {
      await _auth.setLanguageCode('ar');
      await _auth.sendPasswordResetEmail(email: email.trim());
    });
  }

  Future<void> resendVerificationEmail() {
    return ErrorMapper.guard(() async {
      final user = _auth.currentUser;
      if (user == null) throw const Failure.permission();
      await _auth.setLanguageCode('ar');
      await user.sendEmailVerification();
    });
  }

  /// بيحدّث المستخدم من السيرفر ويرجّع هل الإيميل اتأكد.
  Future<bool> reloadAndCheckVerified() {
    return ErrorMapper.guard(() async {
      final user = _auth.currentUser;
      if (user == null) throw const Failure.permission();
      await user.reload();
      return _auth.currentUser?.emailVerified ?? false;
    });
  }

  /// مستند المستخدم الحالي، أو null لو مش موجود أو مفيش تسجيل دخول.
  Future<AppUser?> loadProfile() {
    return ErrorMapper.guard(() async {
      final user = _auth.currentUser;
      if (user == null) return null;
      final snap = await _db.doc(FirestorePaths.user(user.uid)).get();
      final data = snap.data();
      if (data == null) return null;
      return AppUser.fromMap(user.uid, data);
    });
  }

  /// تعديل الاسم والموبايل بس (الإيميل خارج النطاق). الـ Rules بتسمح للمستخدم بتعديل نفسه.
  /// اسم الموظف من عضويته في السنتر (معلم/مساعد)، أو null لو مش موظف.
  ///
  /// اسم السنتر هو المصدر: الأدمن بيعدّله من شاشة الموظفين، والموظف بيعدّله
  /// من حسابه، والاتنين بيقروا منه.
  Future<String?> staffMemberName() {
    return ErrorMapper.guard(() async {
      final user = _auth.currentUser;
      if (user == null) return null;
      final userSnap = await _db.doc(FirestorePaths.user(user.uid)).get();
      final centerId = userSnap.data()?['centerId'];
      if (centerId is! String) return null;
      final memberSnap = await _db
          .doc(FirestorePaths.member(centerId, user.uid))
          .get();
      final data = memberSnap.data();
      final role = data?['role'];
      if (role != 'teacher' && role != 'assistant') return null;
      final name = data?['name'];
      return name is String && name.trim().isNotEmpty ? name.trim() : null;
    });
  }

  /// اسم الطالب في سجله هو (لو الحساب مربوط كطالب)، أو null.
  ///
  /// سجل الطالب هو المصدر: الأدمن بيعدّله من شاشة الطالب، والطالب بيعدّله من
  /// حسابه، والاتنين بيقروا منه (التحية وقايمة الطلاب).
  Future<String?> studentRecordName() {
    return ErrorMapper.guard(() async {
      final user = _auth.currentUser;
      if (user == null) return null;
      final userSnap = await _db.doc(FirestorePaths.user(user.uid)).get();
      final centerId = userSnap.data()?['centerId'];
      if (centerId is! String) return null;
      final studentIds = await _ownStudentIds(centerId, user.uid);
      if (studentIds.isEmpty) return null;
      final studentSnap = await _db
          .doc(FirestorePaths.student(centerId, studentIds.first))
          .get();
      final name = studentSnap.data()?['fullName'];
      return name is String && name.trim().isNotEmpty ? name.trim() : null;
    });
  }

  /// اسم العرض المعتمد للحساب من مصدره الواحد: عضوية الموظف (معلم/مساعد)
  /// أو سجل الطالب، و`null` لو مفيش (ساعتها اسم الحساب نفسه).
  ///
  /// Stream عشان الاسم يتحدّث لوحده في شاشة "حسابي" من غير ما المستخدم
  /// يفتح شاشة التعديل ويحفظ.
  Stream<String?> watchLinkedName() async* {
    final user = _auth.currentUser;
    if (user == null) {
      yield null;
      return;
    }
    final userSnap = await _db.doc(FirestorePaths.user(user.uid)).get();
    final centerId = userSnap.data()?['centerId'];
    if (centerId is! String) {
      yield null;
      return;
    }
    final memberRef = _db.doc(FirestorePaths.member(centerId, user.uid));
    final role = (await memberRef.get()).data()?['role'];
    if (role == 'teacher' || role == 'assistant') {
      yield* memberRef.snapshots().map(
        (snap) => _cleanName(snap.data()?['name']),
      );
      return;
    }
    final studentIds = await _ownStudentIds(centerId, user.uid);
    if (studentIds.isEmpty) {
      yield null;
      return;
    }
    yield* _db
        .doc(FirestorePaths.student(centerId, studentIds.first))
        .snapshots()
        .map((snap) => _cleanName(snap.data()?['fullName']));
  }

  static String? _cleanName(Object? raw) =>
      raw is String && raw.trim().isNotEmpty ? raw.trim() : null;

  /// تعديل بيانات التواصل. الموظف (معلم/مساعد) بيتكتب اسمه في عضويته كمان،
  /// والطالب بيتكتب اسمه في سجله (مع مفتاح البحث)، عشان الأدمن يشوف نفس الاسم.
  Future<void> updateContact({required String name, required String phone}) {
    return ErrorMapper.guard(() async {
      final user = _auth.currentUser;
      if (user == null) throw const Failure.permission();
      final trimmed = name.trim();
      final userRef = _db.doc(FirestorePaths.user(user.uid));
      final userSnap = await userRef.get();
      final centerIds = userCenterIds(userSnap.data());

      final batch = _db.batch();
      batch.update(userRef, <String, dynamic>{
        'name': trimmed,
        'phone': phone,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // الحساب ممكن يكون في أكتر من سنتر: الاسم بيتحدّث في كل عضوية وكل سجل طالب.
      for (final centerId in centerIds) {
        final memberRef = _db.doc(FirestorePaths.member(centerId, user.uid));
        final memberSnap = await memberRef.get();
        final role = memberSnap.data()?['role'];
        if (role == 'teacher' || role == 'assistant') {
          batch.update(memberRef, <String, dynamic>{'name': trimmed});
        }
        // الطالب: الاسم في سجله هو اللي بيتعرض في التحية وقايمة الأدمن.
        for (final sid in await _ownStudentIds(centerId, user.uid)) {
          batch.update(
            _db.doc(FirestorePaths.student(centerId, sid)),
            <String, dynamic>{
              'fullName': trimmed,
              'searchKey': buildSearchKey(trimmed),
            },
          );
        }
      }
      await batch.commit();
    });
  }

  /// ids سجلات الطالب المربوطة بالحساب ده كطالب (مش كولي أمر).
  Future<List<String>> _ownStudentIds(String centerId, String uid) async {
    final snap = await _db
        .collection(FirestorePaths.studentLinks(centerId))
        .where('uid', isEqualTo: uid)
        .get();
    final ids = <String>[];
    for (final doc in snap.docs) {
      final data = doc.data();
      if (data['kind'] != LinkKind.student.wire) continue;
      if (data['status'] != LinkStatus.active.wire) continue;
      final sid = data['studentId'];
      if (sid is String && sid.isNotEmpty) ids.add(sid);
    }
    return ids;
  }

  Future<void> signOut() => ErrorMapper.guard(() => _auth.signOut());

  /// حذف الحساب الحالي نهائيًا (بيانات + حساب Auth).
  ///
  /// الترتيب: منع الأدمن (السنتر ملوش حذف فهيتيتّم) ثم إعادة تحقق بكلمة السر
  /// ثم فك الربط النشط (عشان العدّادات) ثم مسح العضوية ومستند المستخدم
  /// ثم مسح حساب Auth نفسه. تاريخ الحضور والحصص بيفضل لأنه تابع للطالب.
  Future<void> deleteAccount({required String password}) {
    return ErrorMapper.guard(() async {
      final user = _auth.currentUser;
      final email = user?.email;
      if (user == null || email == null) throw const Failure.permission();
      final uid = user.uid;

      final userRef = _db.doc(FirestorePaths.user(uid));
      final userSnap = await userRef.get();
      // الحساب ممكن يكون في أكتر من سنتر: كل السناتر بتتنضّف.
      final centerIds = userCenterIds(userSnap.data());

      final memberRefs = <DocumentReference<Map<String, dynamic>>>[];
      for (final centerId in centerIds) {
        final ref = _db.doc(FirestorePaths.member(centerId, uid));
        final m = await ref.get();
        if (m.exists) {
          if (m.data()?['role'] == 'admin') {
            throw const Failure.validation(
              'مينفعش تحذف حساب أدمن سنتر شغال. السنتر هيفضل من غير أدمن.',
            );
          }
          memberRefs.add(ref);
        }
      }

      try {
        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: email, password: password),
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'wrong-password' ||
            e.code == 'invalid-credential' ||
            e.code == 'invalid-login-credentials') {
          throw const Failure.validation('كلمة السر غير صحيحة.');
        }
        rethrow;
      }

      for (final centerId in centerIds) {
        final snap = await _db
            .collection(FirestorePaths.studentLinks(centerId))
            .where('uid', isEqualTo: uid)
            .get(const GetOptions(source: Source.server));
        for (final doc in snap.docs) {
          final StudentLink link;
          try {
            link = StudentLink.fromMap(doc.id, doc.data());
          } on FormatException {
            continue;
          }
          if (!link.isActive) continue;
          final batch = _db.batch();
          batch.update(doc.reference, StudentLink.toUnlinkMap());
          batch.set(
            _db.doc(FirestorePaths.linkedUser(centerId, uid)),
            <String, dynamic>{
              'count': FieldValue.increment(-1),
              'sid': link.studentId,
            },
            SetOptions(merge: true),
          );
          if (link.kind == LinkKind.guardian) {
            batch.set(
              _db.doc(FirestorePaths.guardianCount(centerId, link.studentId)),
              <String, dynamic>{'count': FieldValue.increment(-1)},
              SetOptions(merge: true),
            );
          }
          await batch.commit();
        }
      }

      final del = _db.batch();
      memberRefs.forEach(del.delete);
      del.delete(userRef);
      await del.commit();

      await user.delete();
    });
  }
}
