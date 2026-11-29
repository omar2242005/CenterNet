import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/firestore_paths.dart';
import '../../../core/state/view_state.dart';
import '../../../core/utils/arabic_normalizer.dart';
import '../../scan/models/pending_scan.dart';
import '../../scan/services/pending_scan_store.dart';
import '../../students/models/student.dart';
import '../models/attendance.dart';
import '../repository/attendance_repository.dart';
import '../rules/attendance_merger.dart';
import 'manual_attendance_state.dart';

/// الحضور اليدوي: طلاب مجموعة الحصة اللي لسه ملهمش حضور، والدوسة على الطالب
/// بتسجّله في الطابور المحلي بنفس مسار المسح.
///
/// * شغال أوفلاين: الكتابة في [PendingScanStore] بس، والمزامنة بعدين في
///   `SyncCubit` بنفس `FirestoreScanRepository.writeAttendance`.
/// * مش بيكرر: الطالب اللي عنده سجل (حاضر/متأخر/بعذر) أو مسحة محلية بيتشال
///   من القايمة، والـ id حتمي (`sessionId_studentId`) فالتكرار مستحيل.
class ManualAttendanceCubit extends Cubit<ManualAttendanceState> {
  ManualAttendanceCubit(
    this._repository,
    this._store, {
    required this.sessionId,
  }) : super(const ManualAttendanceState());

  final AttendanceRepository _repository;
  final PendingScanStore _store;
  final String sessionId;

  List<Student> _students = const <Student>[];
  String? _centerId;
  bool _loading = false;

  Future<void> load() => _load(quiet: false);

  void search(String query) {
    if (isClosed) return;
    emit(state.copyWith(query: query, status: _view(query)));
  }

  /// بيسجّل حضور الطالب محليًا (حاضر، طريقة يدوي).
  Future<ManualRecordResult> record(Student student) async {
    final centerId = _centerId;
    if (centerId == null) return ManualRecordResult.failed;

    final bool added;
    try {
      added = await _store.add(
        PendingScan(
          id: FirestoreIds.attendance(sessionId, student.id),
          sessionId: sessionId,
          studentId: student.id,
          scannedAt: DateTime.now(),
          centerId: centerId,
          attendanceStatus: PendingAttendanceStatus.present,
          method: AttendanceMethod.manual,
        ),
      );
    } on Object {
      return ManualRecordResult.failed;
    }
    _store.syncGuard();

    if (!added) {
      // موجود بالفعل (مسحة أو إدخال سابق): نحدّث القايمة بدل ما نكرر.
      await _load(quiet: true);
      return ManualRecordResult.alreadyRecorded;
    }

    _students = _students.where((s) => s.id != student.id).toList();
    if (!isClosed) emit(state.copyWith(status: _view(state.query)));
    return ManualRecordResult.recorded;
  }

  Future<void> _load({required bool quiet}) async {
    if (_loading || isClosed) return;
    _loading = true;
    if (!quiet) emit(state.copyWith(status: const ViewLoading()));
    try {
      final centerId = await _repository.currentCenterId();
      final session = await _repository.sessionById(sessionId);
      final students = await _repository.groupStudents(
        centerId,
        session.groupId,
      );
      final records = await _repository.sessionAttendance(centerId, sessionId);
      final scans = _store.all();

      final studentsById = <String, Student>{
        for (final s in students) s.id: s,
      };
      final entries = AttendanceMerger.merge(
        sessionId: sessionId,
        records: records,
        pendingScans: scans,
        studentsById: studentsById,
      );
      final covered = AttendanceMerger.coveredStudentIds(
        sessionId: sessionId,
        records: records,
        entries: entries,
      );

      _centerId = centerId;
      _students = students
          .where((s) => !s.isArchived && !covered.contains(s.id))
          .toList()
        ..sort((a, b) => a.fullName.compareTo(b.fullName));

      if (isClosed) return;
      emit(state.copyWith(status: _view(state.query)));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(status: ViewFailed<List<Student>>(failure)));
    } finally {
      _loading = false;
    }
  }

  ViewState<List<Student>> _view(String query) {
    final q = normalizeArabic(query);
    final filtered = q.isEmpty
        ? _students
        : _students
              .where(
                (s) =>
                    normalizeArabic(s.fullName).contains(q) ||
                    s.studentNo.toString().contains(q),
              )
              .toList();
    return listViewState(filtered);
  }
}
