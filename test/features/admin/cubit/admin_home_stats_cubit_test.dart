import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/features/admin/cubit/admin_home_stats_cubit.dart';
import 'package:center_net/features/admin/models/admin_home_stats.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../groups/helpers/fake_groups_repository.dart';
import '../../payments/cubit/payments_cubit_test.dart'
    show archivedStudent, groupWithFee, studentWithGroups;
import '../../payments/helpers/fake_payments_repository.dart';
import '../../students/helpers/fake_students_repository.dart';

void main() {
  late FakePaymentsRepository payments;
  late FakeGroupsRepository groups;
  late FakeStudentsRepository students;

  // نفس بيانات اختبار المدفوعات: كريم في مجموعتين، سارة في واحدة، مؤرشف
  // بمجموعة مؤرشفة، وطالب مؤرشف. شهر الاختبار ثابت 2026/11.
  setUp(() {
    payments = FakePaymentsRepository();
    groups = FakeGroupsRepository(
      groups: [
        groupWithFee('g1', 'رياضيات أ', 45000),
        groupWithFee('g2', 'فيزياء', 30000),
        groupWithFee('g3', 'قديمة', 10000, archived: true),
      ],
    );
    students = FakeStudentsRepository(
      students: [
        studentWithGroups('s1', 'كريم حسن', ['g1', 'g2']),
        studentWithGroups('s2', 'سارة علي', ['g1']),
        studentWithGroups('s3', 'مؤرشف مجموعة', ['g3']),
        archivedStudent('s4', ['g1']),
      ],
    );
  });

  AdminHomeStatsCubit make() => AdminHomeStatsCubit(
    students,
    groups,
    payments,
    now: () => DateTime(2026, 11, 15),
  );

  AdminHomeStats statsOf(AdminHomeStatsCubit c) =>
      (c.state as ViewSuccess<AdminHomeStats>).data;

  test('مفيش دفعات: كل الاشتراكات النشطة متأخرة، والمؤرشف مش بيتحسب', () async {
    final cubit = make();
    await cubit.load();
    final s = statsOf(cubit);
    // 3 طلاب نشطين (s1,s2,s3)، المؤرشف s4 بره.
    expect(s.studentsCount, 3);
    // الاشتراكات النشطة: s1×g1, s1×g2, s2×g1 (g3 مؤرشفة).
    expect(s.paidCount, 0);
    expect(s.unpaidCount, 3);
    expect((s.year, s.month), (2026, 11));
    await cubit.close();
  });

  test('الدفعة المدفوعة بتتحسب، والملغاة ودفعات شهر تاني لأ', () async {
    payments.payments.addAll([
      makePayment(studentId: 's1', groupId: 'g1'),
      makePayment(studentId: 's2', groupId: 'g1', cancelled: true),
      makePayment(studentId: 's1', groupId: 'g2', month: 10),
    ]);
    final cubit = make();
    await cubit.load();
    final s = statsOf(cubit);
    expect(s.paidCount, 1);
    expect(s.unpaidCount, 2);
    await cubit.close();
  });

  test('فشل التحميل بيطلع ViewFailed وإعادة المحاولة بتنجح', () async {
    payments.loadFailure = const Failure.network();
    final cubit = make();
    await cubit.load();
    expect(cubit.state, isA<ViewFailed<AdminHomeStats>>());

    payments.loadFailure = null;
    await cubit.load();
    expect(cubit.state, isA<ViewSuccess<AdminHomeStats>>());
    await cubit.close();
  });

  test('سنتر فاضي: أصفار مش حالة فارغة', () async {
    final cubit = AdminHomeStatsCubit(
      FakeStudentsRepository(students: []),
      FakeGroupsRepository(),
      FakePaymentsRepository(),
      now: () => DateTime(2026, 11, 1),
    );
    await cubit.load();
    final s = statsOf(cubit);
    expect((s.studentsCount, s.paidCount, s.unpaidCount), (0, 0, 0));
    await cubit.close();
  });
}
