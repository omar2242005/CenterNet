import 'package:center_net/app/di.dart';
import 'package:center_net/core/utils/cairo_time.dart';
import 'package:center_net/core/utils/formatters.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:center_net/features/teacher/repository/group_attendance_repository.dart';
import 'package:center_net/features/teacher/screens/student_absence_screen.dart';
import 'package:center_net/features/teacher/student_absence_args.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../../helpers/pump_app.dart';

class _FakeAttendance implements GroupAttendanceSource {
  _FakeAttendance(this.data);

  final GroupAttendanceData data;

  @override
  Future<GroupAttendanceData> load(Group group, {DateTime? now}) async => data;
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  tearDown(() async => sl.reset());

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

  Session session(String id, DateTime start) =>
      Session.fromMap(id, <String, dynamic>{
        'centerId': 'c1',
        'groupId': 'g1',
        'startAt': start,
        'endAt': start.add(const Duration(hours: 1, minutes: 30)),
        'status': 'scheduled',
        'createdBy': 'a1',
      });

  Attendance record(
    String sessionId, {
    bool voided = false,
  }) => Attendance.fromMap('${sessionId}_s1', <String, dynamic>{
    'centerId': 'c1',
    'sessionId': sessionId,
    'studentId': 's1',
    'status': 'present',
    'method': 'qr',
    'scannedAt': DateTime(2026, 11, 20, 15, 5),
    'recordedBy': 't1',
    'voided': voided,
    'voidedBy': voided ? 't1' : null,
    'voidReason': voided ? 'غلطة' : null,
    'voidedAt': voided ? DateTime(2026, 11, 20, 15, 10) : null,
    'paymentStatus': 'unknown',
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    GroupAttendanceData data,
  ) async {
    sl.registerSingleton<GroupAttendanceSource>(_FakeAttendance(data));
    await tester.pumpApp(
      StudentAbsenceScreen(
        args: StudentAbsenceArgs(group: group(), student: student()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('بتعرض الملخص وحالة كل حصة بالنصوص من arb', (tester) async {
    final start = DateTime(2026, 11, 20, 15);
    await pumpScreen(tester, (
      sessions: [session('g1_20261120_1500', start)],
      records: [record('g1_20261120_1500')],
    ));

    expect(find.text(arL10n.absenceSummary(0, 1)), findsOneWidget);
    expect(find.text(arL10n.attendanceStatusPresent), findsOneWidget);

    final cairo = toCairoWallTime(start);
    expect(
      find.text(
        arL10n.absenceWhen(formatDate(arL10n, cairo), formatTime(arL10n, cairo)),
      ),
      findsOneWidget,
    );
  });

  testWidgets('الحضور الملغي بيظهر بليبل "غائب (حضور ملغي)"', (tester) async {
    await pumpScreen(tester, (
      sessions: [session('g1_20261120_1500', DateTime(2026, 11, 20, 15))],
      records: [record('g1_20261120_1500', voided: true)],
    ));

    expect(find.text(arL10n.absenceVoidedLabel), findsOneWidget);
    expect(find.text(arL10n.absenceSummary(1, 1)), findsOneWidget);
  });

  testWidgets('مفيش حصص فاتت = رسالة فاضية', (tester) async {
    await pumpScreen(tester, (sessions: const [], records: const []));

    expect(find.text(arL10n.absenceNoSessions), findsOneWidget);
  });
}
