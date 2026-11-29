import 'package:center_net/app/di.dart';
import 'package:center_net/app/session_role.dart';
import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/home/models/home_destination.dart';
import 'package:center_net/features/student_area/models/monthly_due.dart';
import 'package:center_net/features/student_area/repository/student_data_repository.dart';
import 'package:center_net/features/student_area/screens/child_payments_screen.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../../students/helpers/fake_students_repository.dart';

class _FakeData implements StudentDataRepository {
  _FakeData(this.dues, {this.failure});

  final List<MonthlyDue> dues;
  final Failure? failure;

  @override
  Future<List<MonthlyDue>> loadPayments(Student s) async {
    if (failure != null) throw failure!;
    return dues;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    sl.registerSingleton<SessionRole>(SessionRole()..set(HomeDestination.student));
  });

  tearDown(() async => sl.reset());

  Future<void> pumpScreen(WidgetTester tester, _FakeData data) async {
    sl.registerSingleton<StudentDataRepository>(data);
    await tester.pumpApp(
      ChildPaymentsScreen(student: makeStudent(1, 'أحمد')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('بتعرض المطلوب والمتبقي للشهر الغير مسدد', (tester) async {
    await pumpScreen(
      tester,
      _FakeData([
        const MonthlyDue(month: '202611', requiredAmount: 45000, paidAmount: 10000),
      ]),
    );

    expect(find.text('نوفمبر 2026'), findsOneWidget);
    expect(find.text(arL10n.childPaymentsRemaining), findsOneWidget);
    expect(find.text(arL10n.childPaymentsSettled), findsNothing);
  });

  testWidgets('الشهر المسدد بيعرض تم السداد', (tester) async {
    await pumpScreen(
      tester,
      _FakeData([
        const MonthlyDue(month: '202610', requiredAmount: 45000, paidAmount: 45000),
      ]),
    );

    expect(find.text(arL10n.childPaymentsSettled), findsOneWidget);
    expect(find.text(arL10n.childPaymentsRemaining), findsNothing);
  });

  testWidgets('الفشل بيعرض رسالة بدل ما الشاشة تقع', (tester) async {
    await pumpScreen(tester, _FakeData(const [], failure: const Failure.network()));

    expect(find.text(arL10n.childPaymentsRequired), findsNothing);
    expect(find.byType(ChildPaymentsScreen), findsOneWidget);
  });
}
