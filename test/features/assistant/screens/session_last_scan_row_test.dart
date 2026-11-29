import 'package:center_net/features/assistant/screens/session_details_screen.dart';
import 'package:center_net/features/attendance/models/attendance.dart';
import 'package:center_net/features/attendance/models/attendance_entry.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  Student student() => Student.fromMap('s1', <String, dynamic>{
    'centerId': 'c1',
    'studentNo': 1,
    'fullName': 'أحمد عبد الرحمن',
    'searchKey': 'احمد عبد الرحمن',
    'phone': '',
    'grade': '',
    'createdBy': 'a1',
    'groupIds': const ['g1'],
    'status': 'active',
  });

  AttendanceEntry entry() => AttendanceEntry(
    studentId: 's1',
    student: student(),
    status: AttendanceStatus.present,
    scannedAt: DateTime.utc(2026, 11, 20, 15, 5),
    syncState: AttendanceSyncState.waiting,
    paymentStatus: ScanPaymentStatus.unknown,
  );

  testWidgets('الاسم بياخد عرضه والشارات بتنزل سطر تحت على شاشة ضيقة', (
    tester,
  ) async {
    // عرض شاشة موبايل ضيقة: الاسم مايتكسرش حرف حرف، والشارات تلتف.
    await tester.pumpApp(
      SizedBox(width: 300, child: SessionLastScanRow(entry: entry())),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final name = find.text('أحمد عبد الرحمن');
    expect(name, findsOneWidget);
    // الاسم واخد عرض معقول (مش عمود بكلمة/حرف).
    expect(tester.getSize(name).width, greaterThan(120));

    // كل الشارات ظاهرة.
    expect(find.text(arL10n.attendanceStatusPresent), findsOneWidget);
    expect(find.text(arL10n.attendanceSyncWaiting), findsOneWidget);
  });
}
