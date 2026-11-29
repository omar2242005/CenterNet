import 'package:center_net/core/utils/school_grades.dart';
import 'package:center_net/core/widgets/grade_dropdown_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('بيعرض الصف الحالي ولما تختار صف تاني بيرجّعه', (tester) async {
    String? picked;
    await tester.pumpApp(
      GradeDropdownField(
        label: 'الصف',
        value: 'الصف الأول الثانوي',
        onChanged: (v) => picked = v,
      ),
    );
    expect(find.text('الصف الأول الثانوي'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('grade-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الصف الثاني الثانوي').last);
    await tester.pumpAndSettle();

    expect(picked, 'الصف الثاني الثانوي');
  });

  testWidgets('"بدون تحديد" بيرجّع نص فاضي', (tester) async {
    String? picked;
    await tester.pumpApp(
      GradeDropdownField(
        label: 'الصف',
        value: '',
        onChanged: (v) => picked = v,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('grade-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بدون تحديد').last);
    await tester.pumpAndSettle();

    expect(picked, SchoolGrades.none);
  });

  testWidgets('نص حر قديم مش في القايمة: مفيش كراش والحقل على "بدون تحديد"',
      (tester) async {
    await tester.pumpApp(
      GradeDropdownField(label: 'الصف', value: '٣ ثانوي', onChanged: (_) {}),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('بدون تحديد'), findsOneWidget);
  });

  testWidgets('enabled = false: القايمة مش بتفتح', (tester) async {
    var calls = 0;
    await tester.pumpApp(
      GradeDropdownField(
        label: 'الصف',
        value: '',
        enabled: false,
        onChanged: (_) => calls++,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('grade-dropdown')),
        warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('الصف الأول الابتدائي'), findsNothing);
    expect(calls, 0);
  });
}
