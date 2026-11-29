import '../../groups/models/group.dart';
import '../../payments/models/payment.dart';

/// حساب شهر واحد للطالب: المطلوب والمدفوع (بالقروش).
class MonthlyDue {
  const MonthlyDue({
    required this.month,
    required this.requiredAmount,
    required this.paidAmount,
  });

  /// الشهر بصيغة `yyyyMM`.
  final String month;
  final int requiredAmount;
  final int paidAmount;

  /// الباقي على الطالب (مش بيقل عن صفر).
  int get remaining => requiredAmount > paidAmount ? requiredAmount - paidAmount : 0;

  bool get isSettled => paidAmount >= requiredAmount;

  int get year => int.tryParse(month.substring(0, 4)) ?? 0;
  int get monthNumber => int.tryParse(month.substring(4)) ?? 1;
}

/// المطلوب = مجموع أسعار المجموعات النشطة الحالية، والمدفوع = الدفعات
/// غير الملغاة في الشهر. بنعرض الشهر الحالي + أي شهر فيه دفعة، الأحدث أولًا.
List<MonthlyDue> buildMonthlyDues(
  Iterable<Group> groups,
  Iterable<Payment> payments,
  DateTime now,
) {
  var requiredAmount = 0;
  for (final g in groups) {
    if (!g.isArchived) requiredAmount += g.monthlyFee;
  }
  final paidByMonth = <String, int>{
    Payment.monthKey(now.year, now.month): 0,
  };
  for (final p in payments) {
    if (!p.isPaid) continue;
    paidByMonth[p.month] = (paidByMonth[p.month] ?? 0) + p.amount.round();
  }
  final months = paidByMonth.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final m in months)
      MonthlyDue(
        month: m,
        requiredAmount: requiredAmount,
        paidAmount: paidByMonth[m]!,
      ),
  ];
}
