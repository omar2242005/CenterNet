import 'package:center_net/app/di.dart';
import 'package:center_net/core/services/local_store.dart';
import 'package:center_net/core/services/pending_ops_guard.dart';
import 'package:center_net/features/admin/screens/session_attendance_screen.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/attendance/repository/attendance_repository.dart';
import 'package:center_net/features/attendance/repository/mock_attendance_repository.dart';
import 'package:center_net/features/scan/services/pending_scan_store.dart';
import 'package:center_net/features/sessions/models/session.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../helpers/pump_app.dart';

void main() {
  late final cairo = tz.getLocation('Africa/Cairo');

  late Session session;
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

  Attendance record(String sid) => Attendance.fromMap('${session.id}_$sid', {
    'centerId': 'c1',
    'sessionId': session.id,
    'studentId': sid,
    'status': 'present',
    'method': 'qr',
    'scannedAt': DateTime.utc(2026, 11, 25, 15, 5),
    'recordedBy': 'assistant1',
    'recordedAt': DateTime.utc(2026, 11, 25, 15, 5),
    'voided': false,
    'voidedBy': null,
    'voidReason': null,
    'voidedAt': null,
    'paymentStatus': 'unknown',
  });

  setUpAll(tzdata.initializeTimeZones);

  setUp(() async {
    // حصة فاتت (الأدمن بيصحّح حضور حصة قديمة).
    session = Session.create(
      centerId: 'c1',
      groupId: 'g1',
      cairoStart: tz.TZDateTime(cairo, 2026, 11, 25, 17),
      cairoEnd: tz.TZDateTime(cairo, 2026, 11, 25, 18, 30),
      createdBy: 'u1',
    );
    SharedPreferences.setMockInitialValues({});
    final local = await LocalStore.open();
    store = PendingScanStore(local, PendingOpsGuard());
    repo = MockAttendanceRepository(
      onCurrentCenterId: () async => 'c1',
      onSessionById: (_) async => session,
      onGroupStudents: (_, _) async => [student('s1', 1, 'أحمد علي')],
      onSessionAttendance: (_, _) async => [record('s1')],
    );
  });

  tearDown(() async => sl.reset());

  Future<void> pumpScreen(WidgetTester tester, {Session? header}) async {
    sl.registerSingleton<PendingOpsGuard>(PendingOpsGuard());
    sl.registerSingleton<PendingScanStore>(store);
    sl.registerSingleton<AttendanceRepository>(repo);
    await tester.pumpApp(
      AdminSessionAttendanceScreen(sessionId: session.id, session: header),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('بتعرض عنوان الحصة وحضور حصة فاتت مع تاريخها', (tester) async {
    await pumpScreen(tester, header: session);

    expect(find.text(arL10n.sessionAttendanceTitle), findsOneWidget);
    expect(find.textContaining('25 نوفمبر 2026'), findsOneWidget);
    expect(find.text('أحمد علي'), findsOneWidget);
  });

  testWidgets('شغالة من الـ id لوحده من غير بيانات الحصة', (tester) async {
    await pumpScreen(tester);

    expect(find.text(arL10n.sessionAttendanceTitle), findsOneWidget);
    expect(find.textContaining('25 نوفمبر 2026'), findsNothing);
    expect(find.text('أحمد علي'), findsOneWidget);
  });

  testWidgets('الأدمن يلغي حضور بسبب إجباري على حصة فاتت', (tester) async {
    await pumpScreen(tester, header: session);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(arL10n.attendanceCancelAction));
    await tester.pumpAndSettle();

    // السبب إجباري: الزر مقفول لحد ما يتكتب.
    final confirm = find.widgetWithText(
      FilledButton,
      arL10n.attendanceCancelConfirm,
    );
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'اتسجل على الطالب الغلط',
    );
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(repo.voidCalls, hasLength(1));
    expect(repo.voidCalls.single.centerId, 'c1');
    expect(repo.voidCalls.single.attendanceId, '${session.id}_s1');
    expect(repo.voidCalls.single.reason, 'اتسجل على الطالب الغلط');
  });

  testWidgets('حصة ملغاة: الشارة بتظهر في الهيدر', (tester) async {
    session = Session.fromMap(session.id, <String, dynamic>{
      ...session.toCreateMap(createdAt: DateTime(2026)),
      'status': 'cancelled',
    });
    await pumpScreen(tester, header: session);

    expect(find.text(arL10n.sessionCancelledBadge), findsOneWidget);
  });
}
