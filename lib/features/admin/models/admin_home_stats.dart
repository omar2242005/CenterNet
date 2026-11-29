import '../../groups/models/group.dart';
import '../../payments/cubit/payments_cubit.dart';
import '../../payments/models/payment.dart';
import '../../students/models/student.dart';

/// أرقام رئيسية الأدمن لشهر معيّن.
///
/// * [studentsCount]: الطلاب النشطين (غير المؤرشفين) في السنتر.
/// * [paidCount] و[unpaidCount]: عدد اشتراكات (طالب × مجموعة) المدفوعة وغير
///   المدفوعة في الشهر، بنفس قاعدة شاشة المدفوعات بالظبط (طالب مؤرشف أو
///   مجموعة مؤرشفة مش بتتحسب، والدفعة الملغاة = غير مدفوع). كده الرقم اللي
///   في الكارت هو نفسه اللي بيظهر لما الأدمن يفتح المدفوعات.
/// * "متأخر" = غير مدفوع في الشهر الحالي.
class AdminHomeStats {
  const AdminHomeStats({
    required this.year,
    required this.month,
    required this.studentsCount,
    required this.paidCount,
    required this.unpaidCount,
  });

  final int year;
  final int month;
  final int studentsCount;
  final int paidCount;
  final int unpaidCount;

  factory AdminHomeStats.compute({
    required int year,
    required int month,
    required List<Student> students,
    required List<Group> groups,
    required List<Payment> monthPayments,
  }) {
    final rows = PaymentsCubit.buildRows(
      students,
      groups.where((g) => !g.isArchived).toList(growable: false),
      monthPayments,
    );
    final paid = rows.where((r) => r.isPaid).length;
    return AdminHomeStats(
      year: year,
      month: month,
      studentsCount: students.where((s) => !s.isArchived).length,
      paidCount: paid,
      unpaidCount: rows.length - paid,
    );
  }
}
