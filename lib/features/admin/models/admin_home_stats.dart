import '../../groups/models/group.dart';
import '../../payments/cubit/payments_cubit.dart';
import '../../payments/models/payment.dart';
import '../../students/models/student.dart';

/// أرقام رئيسية الأدمن لشهر معيّن.
///
/// * [studentsCount]: الطلاب النشطين (غير المؤرشفين) في السنتر.
/// * الاشتراكات بنفس قاعدة شاشة المدفوعات بالظبط (طالب مؤرشف أو مجموعة
///   مؤرشفة مش بتتحسب، والدفعة الملغاة = غير مدفوع).
/// * [paidCount]: عدد **الطلاب** اللي دفعوا كل اشتراكاتهم في الشهر (وعندهم
///   اشتراك واحد على الأقل).
/// * [unpaidCount]: عدد **الطلاب** المتأخرين: طالب عليه اشتراك واحد غير مدفوع
///   على الأقل في الشهر الحالي. الطالب المتأخر في مجموعتين بيتحسب مرة واحدة.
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
    final lateStudents = <String>{
      for (final r in rows)
        if (!r.isPaid) r.student.id,
    };
    // مدفوع = ليه اشتراكات وكلها مدفوعة، فمفيش طالب في الكارتين مع بعض.
    final paidStudents = <String>{
      for (final r in rows)
        if (r.isPaid && !lateStudents.contains(r.student.id)) r.student.id,
    };
    return AdminHomeStats(
      year: year,
      month: month,
      studentsCount: students.where((s) => !s.isArchived).length,
      paidCount: paidStudents.length,
      unpaidCount: lateStudents.length,
    );
  }
}
