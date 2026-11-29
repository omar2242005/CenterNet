import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../core/state/view_state.dart';
import '../../attendance/rules/absence_calculator.dart';
import '../../attendance/models/attendance.dart';
import '../../groups/models/group.dart';
import '../../students/models/student.dart';
import '../repository/group_attendance_repository.dart';

enum AbsenceKind { absent, voided, present, late, excused }

/// سطر واحد = حصة واحدة وحالة الطالب فيها.
class StudentSessionRow {
  const StudentSessionRow({required this.at, required this.kind});

  final DateTime at;
  final AbsenceKind kind;
}

class StudentAbsenceState {
  const StudentAbsenceState({
    this.rows = const <StudentSessionRow>[],
    this.loading = true,
    this.failure,
  });

  final List<StudentSessionRow> rows;
  final bool loading;
  final Failure? failure;

  int get absentCount => rows
      .where((r) => r.kind == AbsenceKind.absent || r.kind == AbsenceKind.voided)
      .length;

  ViewState<List<StudentSessionRow>> get view {
    if (loading) return const ViewLoading<List<StudentSessionRow>>();
    final f = failure;
    if (f != null) return ViewFailed<List<StudentSessionRow>>(f);
    return listViewState<StudentSessionRow>(rows);
  }
}

/// حصص الطالب الفايتة وحالته في كل واحدة (القراءة بس، والحساب من AbsenceCalculator).
class StudentAbsenceCubit extends Cubit<StudentAbsenceState> {
  StudentAbsenceCubit(this._attendance, this._group, this._student)
      : super(const StudentAbsenceState());

  final GroupAttendanceRepository _attendance;
  final Group _group;
  final Student _student;

  Future<void> load({DateTime? now}) async {
    emit(const StudentAbsenceState());
    try {
      final clock = now ?? DateTime.now();
      final data = await _attendance.load(_group, now: clock);
      if (isClosed) return;

      final rows = <StudentSessionRow>[];
      for (final session in data.sessions) {
        if (!session.isCountedAt(clock)) continue;

        final sessionRecords = data.records
            .where((r) => r.sessionId == session.id)
            .toList();
        Attendance? record;
        for (final r in sessionRecords) {
          if (r.studentId == _student.id) record = r;
        }

        final isAbsent = AbsenceCalculator.absentStudentIds(
          session: session,
          now: clock,
          students: [_student],
          records: sessionRecords,
        ).contains(_student.id);

        AbsenceKind? kind;
        if (isAbsent) {
          kind = (record?.voided ?? false)
              ? AbsenceKind.voided
              : AbsenceKind.absent;
        } else if (record != null) {
          kind = switch (record.status) {
            AttendanceStatus.present => AbsenceKind.present,
            AttendanceStatus.lateArrival => AbsenceKind.late,
            AttendanceStatus.excused => AbsenceKind.excused,
          };
        }
        if (kind == null) continue;
        rows.add(StudentSessionRow(at: session.startAt, kind: kind));
      }

      emit(StudentAbsenceState(rows: rows, loading: false));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(StudentAbsenceState(loading: false, failure: f));
    }
  }
}