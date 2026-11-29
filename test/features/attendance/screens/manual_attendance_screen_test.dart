import 'package:center_net/app/di.dart';
import 'package:center_net/core/services/local_store.dart';
import 'package:center_net/core/services/pending_ops_guard.dart';
import 'package:center_net/features/attendance/repository/attendance_repository.dart';
import 'package:center_net/features/attendance/repository/mock_attendance_repository.dart';
import 'package:center_net/features/attendance/screens/manual_attendance_screen.dart';
import 'package:center_net/features/scan/services/pending_scan_store.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/pump_app.dart';

void main() {
  const sessionId = 'g1_20261125_1700';

  late PendingScanStore store;

  Student student(String id, int no, String name) => Student.fromMap(id, {
    'centerId': 'c1',
    'studentNo': no,
    'fullName': name,
    'searchKey': name,
    'phone': '',
    'grade': '',
    'createdBy': 'u1',
    'groupIds': const ['g1'],
    'status': 'active',
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final local = await LocalStore.open();
    store = PendingScanStore(local, PendingOpsGuard());
  });

  tearDown(() async => sl.reset());

  Future<void> pumpScreen(
    WidgetTester tester, {
    List<Student> students = const [],
  }) async {
    sl.registerSingleton<PendingScanStore>(store);
    sl.registerSingleton<AttendanceRepository>(
      MockAttendanceRepository(
        onCurrentCenterId: () async => 'c1',
        onSessionById: (_) async => Session.create(
          centerId: 'c1',
          groupId: 'g1',
          cairoStart: DateTime(2026, 11, 25, 17),
          cairoEnd: DateTime(2026, 11, 25, 18),
          createdBy: 'u1',
        ),
        onGroupStudents: (_, _) async => students,
      ),
    );
    await tester.pumpApp(
      ManualAttendanceScreen(
        sessionId: sessionId,
        frame: (context, body) => Scaffold(body: body),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('بتعرض طلاب الحصة اللي لسه ملهمش حضور', (tester) async {
    await pumpScreen(
      tester,
      students: [student('s1', 1, 'أحمد علي'), student('s2', 2, 'منى حسن')],
    );

    expect(find.text('أحمد علي'), findsOneWidget);
    expect(find.text('منى حسن'), findsOneWidget);
    expect(find.text(arL10n.manualAttendanceHint), findsOneWidget);
  });

  testWidgets('الدوسة على حضور بتسجل الطالب وتشيله من القايمة', (tester) async {
    await pumpScreen(
      tester,
      students: [student('s1', 1, 'أحمد علي'), student('s2', 2, 'منى حسن')],
    );

    await tester.tap(find.text(arL10n.manualAttendanceRecord).first);
    await tester.pumpAndSettle();

    expect(find.text('أحمد علي'), findsNothing);
    expect(find.text('منى حسن'), findsOneWidget);
    expect(store.all(), hasLength(1));
    expect(store.all().single.method.wire, 'manual');
    expect(
      find.text(arL10n.manualAttendanceRecorded('أحمد علي')),
      findsOneWidget,
    );
  });

  testWidgets('لما كل الطلاب اتسجلوا بتظهر رسالة فاضية', (tester) async {
    await pumpScreen(tester, students: const []);

    expect(find.text(arL10n.manualAttendanceEmpty), findsOneWidget);
  });
}
