import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/student_area/models/monthly_due.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../payments/helpers/fake_payments_repository.dart';

Group group(String id, int fee, {String status = 'active'}) {
  return Group.fromMap(id, <String, dynamic>{
    'centerId': 'c1',
    'name': id,
    'teacherId': 't1',
    'createdBy': 'a1',
    'monthlyFee': fee,
    'status': status,
  });
}

void main() {
  final now = DateTime(2026, 11, 15);

  test('المطلوب مجموع أسعار المجموعات النشطة بس', () {
    final dues = buildMonthlyDues(
      [group('g1', 45000), group('g2', 30000), group('g3', 99999, status: 'archived')],
      [],
      now,
    );
    expect(dues.single.month, '202611');
    expect(dues.single.requiredAmount, 75000);
    expect(dues.single.paidAmount, 0);
    expect(dues.single.remaining, 75000);
    expect(dues.single.isSettled, isFalse);
  });

  test('المدفوع بيجمع الدفعات غير الملغاة وبيتجاهل الملغاة', () {
    final dues = buildMonthlyDues(
      [group('g1', 45000), group('g2', 30000)],
      [
        makePayment(groupId: 'g1', amount: 45000),
        makePayment(groupId: 'g2', amount: 10000),
        makePayment(groupId: 'g3', amount: 5000, cancelled: true),
      ],
      now,
    );
    expect(dues.single.paidAmount, 55000);
    expect(dues.single.remaining, 20000);
  });

  test('الشهور الأحدث أولًا ومعاها الشهر الحالي حتى من غير دفعات', () {
    final dues = buildMonthlyDues(
      [group('g1', 45000)],
      [makePayment(month: 9, amount: 45000)],
      now,
    );
    expect(dues.map((d) => d.month), ['202611', '202609']);
    expect(dues[1].isSettled, isTrue);
    expect(dues[1].remaining, 0);
  });

  test('من غير مجموعات المطلوب صفر والمدفوع زيادة مش بيطلع باقي', () {
    final dues = buildMonthlyDues([], [makePayment(amount: 100)], now);
    expect(dues.single.requiredAmount, 0);
    expect(dues.single.paidAmount, 100);
    expect(dues.single.remaining, 0);
  });

  test('رقم السنة والشهر من المفتاح', () {
    const due = MonthlyDue(month: '202603', requiredAmount: 0, paidAmount: 0);
    expect(due.year, 2026);
    expect(due.monthNumber, 3);
  });
}
