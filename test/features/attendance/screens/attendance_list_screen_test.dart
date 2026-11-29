import 'package:center_net/app/di.dart';
import 'package:center_net/core/services/local_store.dart';
import 'package:center_net/core/services/pending_ops_guard.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/attendance/repository/attendance_repository.dart';
import 'package:center_net/features/attendance/repository/mock_attendance_repository.dart';
import 'package:center_net/features/attendance/screens/attendance_list_screen.dart';
import 'package:center_net/features/scan/models/pending_scan.dart';
import 'package:center_net/features/scan/services/pending_scan_store.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/pump_app.dart';

void main() {
  const sessionId = 'g1_20261125_1700';

  late MockAttendanceRepository repo;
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

  Attendance record(String sid) => Attendance.fromMap('${sessionId}_$sid', {
    'centerId': 'c1',
    'sessionId': sessionId,
    'studentId': sid,
    'status': 'present',
    'method': 'qr',
    'scannedAt': DateTime.utc(2026, 11, 25, 15, 5),
    'recordedBy': 'u1',
    'recordedAt': DateTime.utc(2026, 11, 25, 15, 5),
    'voided': false,
    'voidedBy': null,
    'voidReason': null,
    'voidedAt': null,
    'paymentStatus': 'unknown',
  });

  setUpAll(tzdata.initializeTimeZones);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final local = await LocalStore.open();
    store = PendingScanStore(local, PendingOpsGuard());
    repo = MockAttendanceRepository(
      onCurrentCenterId: () async => 'c1',
      onSessionById: (_) async => Session.create(
        centerId: 'c1',
        groupId: 'g1',
        cairoStart: DateTime(2026, 11, 25, 17),
        cairoEnd: DateTime(2026, 11, 25, 18),
        createdBy: 'u1',
      ),
      onGroupStudents: (_, _) async => [student('s1', 1, 'أحمد علي')],
      onSessionAttendance: (_, _) async => [record('s1')],
    );
  });

  tearDown(() async => sl.reset());

  Future<void> pumpScreen(WidgetTester tester) async {
    sl.registerSingleton<PendingOpsGuard>(PendingOpsGuard());
    sl.registerSingleton<PendingScanStore>(store);
    sl.registerSingleton<AttendanceRepository>(repo);
    await tester.pumpApp(
      AttendanceListScreen(
        sessionId: sessionId,
        frame: (context, body) => Scaffold(body: body),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('إلغاء الحضور محتاج سبب قبل ما يتأكد', (tester) async {
    await pumpScreen(tester);
    expect(find.text('أحمد علي'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(arL10n.attendanceCancelAction));
    await tester.pumpAndSettle();

    // زر التأكيد مقفول قبل كتابة السبب.
    final confirm = find.widgetWithText(
      FilledButton,
      arL10n.attendanceCancelConfirm,
    );
    expect(confirm, findsOneWidget);
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'دخل بالغلط',
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);

    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(repo.voidCalls, hasLength(1));
    expect(repo.voidCalls.single.attendanceId, '${sessionId}_s1');
    expect(repo.voidCalls.single.reason, 'دخل بالغلط');
  });

  testWidgets('التحويل بيختار الطالب الصح ويأكد قبل التنفيذ', (tester) async {
    repo = MockAttendanceRepository(
      onCurrentCenterId: () async => 'c1',
      onSessionById: (_) async => Session.create(
        centerId: 'c1',
        groupId: 'g1',
        cairoStart: DateTime(2026, 11, 25, 17),
        cairoEnd: DateTime(2026, 11, 25, 18),
        createdBy: 'u1',
      ),
      onGroupStudents: (_, _) async => [
        student('s1', 1, 'أحمد علي'),
        student('s2', 2, 'منى حسن'),
      ],
      onSessionAttendance: (_, _) async => [record('s1')],
    );
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(arL10n.attendanceTransferAction));
    await tester.pumpAndSettle();

    // نافذة اختيار الطالب.
    expect(find.text(arL10n.attendanceTransferPick), findsOneWidget);
    await tester.tap(find.text('منى حسن'));
    await tester.pumpAndSettle();

    // تأكيد.
    await tester.tap(
      find.widgetWithText(FilledButton, arL10n.attendanceTransferAction),
    );
    await tester.pumpAndSettle();

    expect(repo.transferCalls, hasLength(1));
    expect(repo.transferCalls.single.fromStudentId, 's1');
    expect(repo.transferCalls.single.toStudentId, 's2');
    expect(repo.transferCalls.single.reason, 'تحويل إلى منى حسن');
  });

  testWidgets('مسحة لسه في الطابور بيتشال منها من غير سبب', (tester) async {
    repo = MockAttendanceRepository(
      onCurrentCenterId: () async => 'c1',
      onSessionById: (_) async => Session.create(
        centerId: 'c1',
        groupId: 'g1',
        cairoStart: DateTime(2026, 11, 25, 17),
        cairoEnd: DateTime(2026, 11, 25, 18),
        createdBy: 'u1',
      ),
      onGroupStudents: (_, _) async => [student('s1', 1, 'أحمد علي')],
      onSessionAttendance: (_, _) async => const [],
    );
    await store.add(
      PendingScan(
        id: '${sessionId}_s1',
        sessionId: sessionId,
        studentId: 's1',
        scannedAt: DateTime.now(),
        centerId: 'c1',
        attendanceStatus: PendingAttendanceStatus.present,
      ),
    );
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text(arL10n.attendanceQueueRemove), findsOneWidget);
    await tester.tap(find.text(arL10n.attendanceQueueRemove));
    await tester.pumpAndSettle();

    expect(store.all(), isEmpty);
    expect(repo.voidCalls, isEmpty);
  });
}
