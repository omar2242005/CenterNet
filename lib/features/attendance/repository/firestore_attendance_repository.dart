import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/errors/failure.dart';
import '../../../core/firestore_paths.dart';
import '../../sessions/models/session.dart';
import '../../students/models/student.dart';
import '../../students/repository/student_reader.dart';
import '../models/attendance.dart';
import 'attendance_repository.dart';

/// قراءات الحضور من Firestore لكل الأدوار اللي بتشوف حضور.
///
/// persistence مفعّل في التطبيق، فالقراءة بتشمل الكاش المحلي لما الشبكة
/// مقطوعة (وده المقصود في قائمة الحضور: المسحات المعلّقة بتتدمج مع
/// سجلات Firestore).
class FirestoreAttendanceRepository implements AttendanceRepository {
  FirestoreAttendanceRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  late final StudentReader _students = StudentReader(_db);

  static const Duration timeout = Duration(seconds: 20);

  @override
  Future<String> currentCenterId() {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final snap = await _db
          .doc(FirestorePaths.user(uid))
          .get()
          .timeout(timeout);
      final centerId = snap.data()?['centerId'];
      if (centerId is! String) {
        throw const Failure.permission(
          message: 'حسابك غير مرتبط بأي سنتر بعد.',
        );
      }
      return centerId;
    });
  }

  @override
  Future<Session> sessionById(String sessionId) {
    return ErrorMapper.guard(() async {
      final centerId = await currentCenterId();
      final snap = await _db
          .doc(FirestorePaths.session(centerId, sessionId))
          .get()
          .timeout(timeout);
      final data = snap.data();
      if (data == null) throw const Failure.notFound();
      try {
        return Session.fromMap(snap.id, data);
      } on FormatException {
        throw const Failure.unknown();
      }
    });
  }

  @override
  Future<Set<String>> groupStudentIds(String centerId, String groupId) {
    return ErrorMapper.guard(() async {
      _requireUid();
      // [بند 6] مفيش list على الطلاب للموظف: الـ ids من مستند المجموعة
      // (studentIds) وبعدين get لكل طالب (عشان نستبعد المؤرشفين).
      final students = await _students.readGroupStudents(centerId, groupId);
      return <String>{
        for (final s in students)
          if (!s.isArchived && s.isInGroup(groupId)) s.id,
      };
    });
  }

  @override
  Future<List<Student>> groupStudents(String centerId, String groupId) {
    return ErrorMapper.guard(() async {
      _requireUid();
      final students = await _students.readGroupStudents(centerId, groupId);
      return <Student>[
        for (final s in students)
          if (s.isInGroup(groupId)) s,
      ];
    });
  }

  @override
  Future<List<Attendance>> sessionAttendance(String centerId, String sessionId) {
    return ErrorMapper.guard(() async {
      _requireUid();
      final snap = await _db
          .collection(FirestorePaths.attendance(centerId))
          .where('sessionId', isEqualTo: sessionId)
          .get()
          .timeout(timeout);
      final out = <Attendance>[];
      for (final doc in snap.docs) {
        try {
          out.add(Attendance.fromMap(doc.id, doc.data()));
        } on FormatException {
          continue; // مستند تالف: بنتخطاه
        }
      }
      return out;
    });
  }

  @override
  Future<void> voidAttendance({
    required String centerId,
    required String attendanceId,
    required String reason,
  }) {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final trimmed = reason.trim();
      if (trimmed.isEmpty) {
        throw const Failure.validation('لازم تكتب سبب الإلغاء.');
      }
      await _db
          .doc(FirestorePaths.attendanceDoc(centerId, attendanceId))
          .update(Attendance.toVoidMap(voidedBy: uid, reason: trimmed))
          .timeout(timeout);
    });
  }

  @override
  Future<void> transferAttendance({
    required String centerId,
    required String sessionId,
    required String fromStudentId,
    required String toStudentId,
    required String reason,
  }) {
    return ErrorMapper.guard(() async {
      final uid = _requireUid();
      final trimmed = reason.trim();
      if (trimmed.isEmpty) {
        throw const Failure.validation('لازم سبب للتحويل.');
      }
      if (fromStudentId == toStudentId) {
        throw const Failure.validation('الطالب هو هو.');
      }

      final fromRef = _db.doc(
        FirestorePaths.attendanceDoc(
          centerId,
          FirestoreIds.attendance(sessionId, fromStudentId),
        ),
      );
      final created = Attendance.create(
        centerId: centerId,
        sessionId: sessionId,
        studentId: toStudentId,
        status: AttendanceStatus.present,
        method: AttendanceMethod.manual,
        recordedBy: uid,
      );
      final toRef = _db.doc(
        FirestorePaths.attendanceDoc(centerId, created.id),
      );

      // batch واحد: إما الاتنين ينجحوا أو مفيش حاجة تتكتب.
      final batch = _db.batch()
        ..update(fromRef, Attendance.toVoidMap(voidedBy: uid, reason: trimmed))
        ..set(toRef, created.toCreateMap());
      await batch.commit().timeout(timeout);
    });
  }

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure.permission();
    return uid;
  }
}
