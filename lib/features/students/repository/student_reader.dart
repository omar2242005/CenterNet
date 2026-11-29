import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/failure.dart';
import '../../../core/firestore_paths.dart';
import '../models/student.dart';

/// قراءة طلاب المجموعات للمعلم/المساعد.
///
/// الـ Rules مبتسمحش للموظف بـ list على الطلاب (بند 6): بيقرا `studentIds` من
/// مستند المجموعة وبعدين get لكل طالب، والـ Rules بتسمح بالـ get لو الموظف في
/// مجموعة من مجموعات الطالب (`student.groupIds`).
///
/// * الـ gets بتتعمل بالتوازي على دفعات ([_parallel]).
/// * مستند مش موجود أو تالف بنتخطاه.
/// * رفض الصلاحيات أو انقطاع الشبكة على طالب واحد بنتخطاه (قايمة ناقصة أحسن من
///   شاشة فاضية بسبب طالب واحد، ونفس سلوك الاستعلام القديم أوفلاين). لو *كل*
///   الطلاب فشلوا بنرمي أول خطأ عشان مانعرضش قايمة فاضية على إنها حقيقية.
///
/// بيرمي استثناءات Firebase/Failure زي ما هي؛ اللي بيناديه بيلفّها بـ
/// `ErrorMapper.guard`.
class StudentReader {
  const StudentReader(this._db);

  final FirebaseFirestore _db;

  static const Duration timeout = Duration(seconds: 20);
  static const int _parallel = 20;
  static const Set<String> _skippableCodes = <String>{
    'permission-denied',
    'unavailable',
  };
  static final RegExp _validId = RegExp(r'^[A-Za-z0-9]+$');

  /// `studentIds` من map مستند مجموعة. مستند قديم من غير الحقل = فاضية.
  static List<String> studentIdsOf(Map<String, dynamic> groupData) {
    final raw = groupData['studentIds'];
    return raw is List ? raw.whereType<String>().toList() : <String>[];
  }

  /// ids طلاب مجموعة من مستندها (قراءة حديثة، مش من نسخة قديمة في الذاكرة).
  Future<List<String>> readGroupStudentIds(
    String centerId,
    String groupId,
  ) async {
    final snap = await _db
        .doc(FirestorePaths.group(centerId, groupId))
        .get()
        .timeout(timeout);
    final data = snap.data();
    if (data == null) throw const Failure.notFound();
    return studentIdsOf(data);
  }

  /// طلاب مجموعة (نشطين ومؤرشفين)، مرتبين بالرقم التسلسلي.
  Future<List<Student>> readGroupStudents(
    String centerId,
    String groupId,
  ) async {
    final ids = await readGroupStudentIds(centerId, groupId);
    return readStudents(centerId, ids);
  }

  /// بيجيب الطلاب بالـ ids (من غير تكرار)، مرتبين بالرقم التسلسلي.
  Future<List<Student>> readStudents(
    String centerId,
    Iterable<String> ids,
  ) async {
    final unique = <String>{
      for (final id in ids)
        if (_validId.hasMatch(id)) id,
    }.toList();
    if (unique.isEmpty) return <Student>[];

    final out = <Student>[];
    var skipped = 0;
    FirebaseException? firstSkipped;

    Future<DocumentSnapshot<Map<String, dynamic>>?> tryGet(String id) async {
      try {
        return await _db
            .doc(FirestorePaths.student(centerId, id))
            .get()
            .timeout(timeout);
      } on FirebaseException catch (e) {
        if (!_skippableCodes.contains(e.code)) rethrow;
        skipped++;
        firstSkipped ??= e;
        return null;
      }
    }

    for (var i = 0; i < unique.length; i += _parallel) {
      final chunk = unique.sublist(
        i,
        math.min(i + _parallel, unique.length),
      );
      final snaps = await Future.wait(chunk.map(tryGet));
      for (final snap in snaps) {
        final data = snap?.data();
        if (snap == null || data == null) continue;
        try {
          out.add(Student.fromMap(snap.id, data));
        } on FormatException {
          continue; // مستند تالف: بنتخطاه
        }
      }
    }

    final failure = firstSkipped;
    if (failure != null && skipped == unique.length) throw failure;

    out.sort((a, b) => a.studentNo.compareTo(b.studentNo));
    return out;
  }
}
