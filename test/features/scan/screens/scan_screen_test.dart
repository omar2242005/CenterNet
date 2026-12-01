import 'package:center_net/core/widgets/app_button.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/scan/models/pending_scan.dart';
import 'package:center_net/features/scan/models/scan_setup.dart';
import 'package:center_net/features/scan/screens/scan_screen.dart';
import 'package:center_net/features/scan/services/scan_recorder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

void main() {
  late MemoryScanRecorder recorder;
  late ValueChanged<String> sendCode;

  ScanSetup setup({
    Map<String, String>? studentLabels,
    Set<String>? alreadyRecorded,
  }) => ScanSetup(
    centerId: 'c1',
    sessionId: 'g1_20261120_1700',
    sessionStart: DateTime.now().subtract(const Duration(minutes: 1)),
    groupStudentIds: {'s1', 's2'},
    studentLabels: studentLabels,
    alreadyRecordedStudentIds: alreadyRecorded,
  );

  /// مقاس تليفون عادي: أزرار وضع العرض لازم تبان كلها من غير سكرول.
  void sizeScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> open(
    WidgetTester tester, {
    ScanSetup? custom,
    bool showDemoCases = false,
  }) async {
    sizeScreen(tester);
    recorder = MemoryScanRecorder();
    await tester.pumpApp(
      ScanScreen(
        setup: custom ?? setup(),
        recorder: recorder,
        showDemoCases: showDemoCases,
        // كاميرا وهمية: بنخزّن الـ callback ونستدعيه بإيدينا.
        cameraBuilder: (context, onCode) {
          sendCode = onCode;
          return const SizedBox.expand();
        },
      ),
    );
    await tester.pump();
  }

  Future<void> tapCase(WidgetTester tester, String label) async {
    final button = find.widgetWithText(AppButton, label);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('بيبدأ بحالة الانتظار', (tester) async {
    await open(tester);
    expect(find.text(arL10n.scanWaiting), findsOneWidget);
  });

  testWidgets('رمز صالح من الكاميرا بيظهر رسالة نجاح والعدّاد', (tester) async {
    await open(tester);

    sendCode('c1:s1');
    await tester.pumpAndSettle();

    expect(find.text(arL10n.scanRecordedPresent('s1')), findsOneWidget);
    expect(find.text(arL10n.scanCountPresent(1)), findsOneWidget);
    expect(recorder.scans, hasLength(1));
    // الكاميرا بتسجّل بطريقة qr (والـ Rules بتشترط scannedAt معاها).
    expect(recorder.scans.single.method, AttendanceMethod.qr);
    expect(recorder.scans.single.scannedAt, isNotNull);
  });

  testWidgets('رمز سنتر تاني من الكاميرا بيظهر رفض', (tester) async {
    await open(tester);

    sendCode('c2:s1');
    await tester.pumpAndSettle();

    expect(find.text(arL10n.scanOtherCenter), findsOneWidget);
    expect(find.text(arL10n.scanCountRejected(1)), findsOneWidget);
    expect(recorder.scans, isEmpty);
  });

  testWidgets('أزرار وضع العرض مخفية لما showDemoCases = false', (
    tester,
  ) async {
    await open(tester);

    expect(find.text(arL10n.scanDemoCasesTitle), findsNothing);
    expect(find.text(arL10n.scanDemoCasePresentPaid), findsNothing);
  });

  testWidgets('وضع العرض: زر لكل شكل من غير أي تسجيل', (tester) async {
    await open(tester, showDemoCases: true);

    expect(find.text(arL10n.scanDemoCasesTitle), findsOneWidget);

    await tapCase(tester, arL10n.scanDemoCasePresentPaid);
    expect(
      find.text(arL10n.scanRecordedPresent(arL10n.scanDemoStudentName(1))),
      findsOneWidget,
    );
    expect(find.text(arL10n.paymentsFilterPaid), findsOneWidget);
    expect(find.text(arL10n.scanCountPresent(1)), findsOneWidget);

    await tapCase(tester, arL10n.scanDemoCasePresentUnpaid);
    expect(
      find.text(arL10n.scanRecordedPresent(arL10n.scanDemoStudentName(2))),
      findsOneWidget,
    );
    expect(find.text(arL10n.paymentsFilterUnpaid), findsOneWidget);
    expect(find.text(arL10n.scanCountPresent(2)), findsOneWidget);

    // الحصة في الاختبار لسه في أولها، والزر لازم يوري شكل «متأخر» برضه.
    await tapCase(tester, arL10n.scanDemoCaseLatePaid);
    expect(
      find.text(arL10n.scanRecordedLate(arL10n.scanDemoStudentName(3))),
      findsOneWidget,
    );
    expect(find.text(arL10n.paymentsFilterPaid), findsOneWidget);
    expect(find.text(arL10n.scanCountLate(1)), findsOneWidget);

    await tapCase(tester, arL10n.scanDemoCaseLateUnpaid);
    expect(
      find.text(arL10n.scanRecordedLate(arL10n.scanDemoStudentName(4))),
      findsOneWidget,
    );
    expect(find.text(arL10n.paymentsFilterUnpaid), findsOneWidget);
    expect(find.text(arL10n.scanCountLate(2)), findsOneWidget);

    await tapCase(tester, arL10n.scanDemoCaseAlready);
    expect(
      find.text(arL10n.scanAlreadyRegistered(arL10n.scanDemoStudentName(5))),
      findsOneWidget,
    );

    await tapCase(tester, arL10n.scanDemoCaseOtherCenter);
    expect(find.text(arL10n.scanOtherCenter), findsOneWidget);
    expect(find.text(arL10n.scanDemoOtherCenterNote), findsOneWidget);

    await tapCase(tester, arL10n.scanDemoCaseNotRegistered);
    expect(
      find.text(arL10n.scanNotRegistered(arL10n.scanDemoStudentName(6))),
      findsOneWidget,
    );
    // شرح «سنتر آخر» مبيظهرش مع حالة تانية.
    expect(find.text(arL10n.scanDemoOtherCenterNote), findsNothing);

    await tapCase(tester, arL10n.scanDemoCaseInvalid);
    // الزر والرد ليهم نفس النص، فبنتأكد من الاتنين ومن عدّاد الرفض (3 حالات).
    expect(find.text(arL10n.scanInvalidCode), findsNWidgets(2));
    expect(find.text(arL10n.scanCountRejected(3)), findsOneWidget);

    // أهم حاجة: ولا مسحة اتحفظت ولا حاجة في طابور المزامنة.
    expect(recorder.scans, isEmpty);
    expect(find.text(arL10n.scanPendingCount(0)), findsOneWidget);
  });

  testWidgets('وضع العرض: بيسيب الطالب المتسجل ويختار غيره', (tester) async {
    await open(
      tester,
      custom: setup(alreadyRecorded: {'s1'}),
      showDemoCases: true,
    );

    await tapCase(tester, arL10n.scanDemoCasePresentPaid);

    // s1 متسجل على السيرفر، فالزر بيختار s2 ويطلع نجاح مش «مسجّل بالفعل».
    expect(
      find.text(arL10n.scanRecordedPresent(arL10n.scanDemoStudentName(1))),
      findsOneWidget,
    );
    expect(recorder.scans, isEmpty);
  });

  testWidgets('وضع العرض: لو كل الطلاب متسجلين بيطلع «مسجّل بالفعل»', (
    tester,
  ) async {
    await open(
      tester,
      custom: setup(alreadyRecorded: {'s1', 's2'}),
      showDemoCases: true,
    );

    await tapCase(tester, arL10n.scanDemoCasePresentPaid);

    // مفيش مرشح، فالزر بيستخدم أول طالب في المجموعة — وهو متسجل، فالرد
    // بيطلع «مسجّل بالفعل» بنفس اسم العرض.
    expect(
      find.text(arL10n.scanAlreadyRegistered(arL10n.scanDemoStudentName(1))),
      findsOneWidget,
    );
    expect(recorder.scans, isEmpty);
  });

  testWidgets('وضع العرض: أسماء حقيقية بتفضل زي ما هي في الرد', (tester) async {
    await open(tester, custom: setup(studentLabels: {'s1': 'أحمد علي · 1'}));

    sendCode('c1:s1');
    await tester.pumpAndSettle();

    expect(
      find.text(arL10n.scanRecordedPresent('أحمد علي · 1')),
      findsOneWidget,
    );
  });
  testWidgets('الحضور اليدوي: بيسجل بالاسم بطريقة manual', (tester) async {
    await open(
      tester,
      custom: setup(
        studentLabels: {'s1': 'أحمد علي · 1', 's2': 'سارة محمد · 2'},
      ),
    );

    await tester.tap(
      find.widgetWithText(AppButton, arL10n.manualAttendanceButton),
    );
    await tester.pumpAndSettle();

    // عنوان الشيت نفس نص الزر، فبنتأكد من حقل البحث والقايمة.
    expect(find.text(arL10n.attendanceSearchHint), findsOneWidget);
    expect(find.text('أحمد علي · 1'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(Row, 'أحمد علي · 1'),
        matching: find.byType(TextButton),
      ),
    );
    await tester.pumpAndSettle();

    final scan = recorder.scans.single;
    expect(scan.studentId, 's1');
    expect(scan.method, AttendanceMethod.manual);
    expect(scan.attendanceStatus, PendingAttendanceStatus.present);
    expect(
      find.text(arL10n.manualAttendanceRecorded('أحمد علي · 1')),
      findsOneWidget,
    );
    // اختفى من القايمة بعد التسجيل.
    expect(find.text('أحمد علي · 1'), findsNothing);
    expect(find.text('سارة محمد · 2'), findsOneWidget);
  });

  testWidgets('الحضور اليدوي: الطالب المتسجل مش في القايمة', (tester) async {
    await open(
      tester,
      custom: setup(
        studentLabels: {'s1': 'أحمد علي · 1', 's2': 'سارة محمد · 2'},
        alreadyRecorded: {'s1'},
      ),
    );

    await tester.tap(
      find.widgetWithText(AppButton, arL10n.manualAttendanceButton),
    );
    await tester.pumpAndSettle();

    expect(find.text('أحمد علي · 1'), findsNothing);
    expect(find.text('سارة محمد · 2'), findsOneWidget);
  });
}
