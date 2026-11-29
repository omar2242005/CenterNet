import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:center_net/features/teacher/cubit/student_absence_cubit.dart';
import 'package:center_net/features/teacher/repository/group_attendance_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAttendance implements GroupAttendanceSource {
  _FakeAttendance(this.data, {this.failure});

  final GroupAttendanceData data;
  final Failure? failure;

  @override
  Future<GroupAttendanceData> load(Group group, {DateTime? now}) async {
    final f = failure;
    if (f != null) throw f;
    return data;
  }
}

void main() {
  final now = DateTime(2026, 11, 25, 20);

  Group group() => Group.fromMap('g1', <String, dynamic>{
    'centerId': 'c1',
    'name': 'جبر',
    'teacherId': 't1',
    'createdBy': 'a1',
    'slots': const <Map<String, dynamic>>[],
    'status': 'active',
  });

  Student student() => Student.fromMap('s1', <String, dynamic>{
    'centerId': 'c1',
    'studentNo': 1,
    'fullName': 'أحمد',
    'searchKey': 'احمد',
    'phone': '',
    'grade': '',
    'createdBy': 'a1',
    'groupIds': const ['g1'],
    'status': 'active',
  });

  Session session(
    String id, {
    DateTime? start,
    DateTime? end,
    String status = 'scheduled',
  }) => Session.fromMap(id, <String, dynamic>{
    'centerId': 'c1',
    'groupId': 'g1',
    'startAt': start ?? DateTime(2026, 11, 20, 17),
    'endAt': end ?? DateTime(2026, 11, 20, 18, 30),
    'status': status,
    'createdBy': 'a1',
  });

  Attendance record(
    String sessionId, {
    String status = 'present',
    bool voided = false,
    String studentId = 's1',
  }) => Attendance.fromMap('${sessionId}_$studentId', <String, dynamic>{
    'centerId': 'c1',
    'sessionId': sessionId,
    'studentId': studentId,
    'status': status,
    'method': 'qr',
    'scannedAt': DateTime(2026, 11, 20, 17, 5),
    'recordedBy': 't1',
    'voided': voided,
    'voidedBy': voided ? 't1' : null,
    'voidReason': voided ? 'غلطة' : null,
    'voidedAt': voided ? DateTime(2026, 11, 20, 17, 10) : null,
    'paymentStatus': 'unknown',
  });

  StudentAbsenceCubit cubit(GroupAttendanceData data, {Failure? failure}) =>
      StudentAbsenceCubit(
        _FakeAttendance(data, failure: failure),
        group(),
        student(),
      );

  test('حضر → سطر حاضر ومفيش غياب', () async {
    final c = cubit((
      sessions: [session('g1_20261120_1700')],
      records: [record('g1_20261120_1700')],
    ));
    await c.load(now: now);

    expect(c.state.rows, hasLength(1));
    expect(c.state.rows.single.kind, AbsenceKind.present);
    expect(c.state.absentCount, 0);
  });

  test('مفيش سجل → غايب', () async {
    final c = cubit((
      sessions: [session('g1_20261120_1700')],
      records: const [],
    ));
    await c.load(now: now);

    expect(c.state.rows.single.kind, AbsenceKind.absent);
    expect(c.state.absentCount, 1);
  });

  test('حضور ملغي → غايب (حضور ملغي) وبيتحسب غياب', () async {
    final c = cubit((
      sessions: [session('g1_20261120_1700')],
      records: [record('g1_20261120_1700', voided: true)],
    ));
    await c.load(now: now);

    expect(c.state.rows.single.kind, AbsenceKind.voided);
    expect(c.state.absentCount, 1);
  });

  test('متأخر وبعذر ليهم حالتهم', () async {
    final c = cubit((
      sessions: [session('g1_20261120_1700'), session('g1_20261121_1700')],
      records: [
        record('g1_20261120_1700', status: 'late'),
        record('g1_20261121_1700', status: 'excused'),
      ],
    ));
    await c.load(now: now);

    expect(
      c.state.rows.map((r) => r.kind),
      [AbsenceKind.late, AbsenceKind.excused],
    );
    expect(c.state.absentCount, 0);
  });

  test('حصة ملغاة أو لسه ماخلصتش مش بتتحسب', () async {
    final c = cubit((
      sessions: [
        session('g1_20261120_1700', status: 'cancelled'),
        session(
          'g1_20261126_1700',
          start: DateTime(2026, 11, 26, 17),
          end: DateTime(2026, 11, 26, 18, 30),
        ),
      ],
      records: const [],
    ));
    await c.load(now: now);

    expect(c.state.rows, isEmpty);
    expect(c.state.view, isA<ViewEmpty<List<StudentSessionRow>>>());
  });

  test('فشل القراءة بيظهر كخطأ', () async {
    final c = cubit((sessions: const [], records: const []),
        failure: const Failure.network());
    await c.load(now: now);

    expect(c.state.view, isA<ViewFailed<List<StudentSessionRow>>>());
  });
}
