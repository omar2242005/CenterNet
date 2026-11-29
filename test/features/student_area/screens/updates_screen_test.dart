import 'package:center_net/app/di.dart';
import 'package:center_net/app/session_role.dart';
import 'package:center_net/features/home/models/home_destination.dart';
import 'package:center_net/features/student_area/models/child_data.dart';
import 'package:center_net/features/student_area/models/updates_args.dart';
import 'package:center_net/features/student_area/repository/student_data_repository.dart';
import 'package:center_net/features/student_area/screens/updates_screen.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../../students/helpers/fake_students_repository.dart';

/// غياب واحد قديم، وعلامة "آخر فتح" بتتحكم فيها كل حالة.
class _FakeData implements StudentDataRepository {
  _FakeData(this.seenAt);

  final DateTime? seenAt;
  final List<String> marked = <String>[];

  @override
  Future<ChildSummary> loadSummary(Student s) async => ChildSummary(
    attendance: AttendanceHistory(
      const [],
      [AbsenceRow(groupName: 'جبر', when: DateTime(2026, 11, 1, 17))],
    ),
    results: const ResultsData(items: [], average: null),
    sessions: const [],
  );

  @override
  Future<DateTime?> loadUpdatesSeenAt(Student s) async => seenAt;

  @override
  Future<void> markUpdatesSeen(Student s) async => marked.add(s.id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    sl.registerSingleton<SessionRole>(SessionRole()..set(HomeDestination.student));
  });

  tearDown(() async => sl.reset());

  Future<_FakeData> pumpScreen(WidgetTester tester, DateTime? seenAt) async {
    final data = _FakeData(seenAt);
    sl.registerSingleton<StudentDataRepository>(data);
    await tester.pumpApp(
      UpdatesScreen(
        args: UpdatesArgs(students: [makeStudent(1, 'أحمد')], guardian: false),
      ),
    );
    await tester.pumpAndSettle();
    return data;
  }

  testWidgets('أول مرة: السطر جديد وبيتسجل وقت الفتح', (tester) async {
    final data = await pumpScreen(tester, null);

    expect(find.text(arL10n.updatesNew), findsOneWidget);
    expect(data.marked, ['s1']);
  });

  testWidgets('بعد ما اتشاف قبل كده: مفيش شارة جديد', (tester) async {
    await pumpScreen(tester, DateTime(2026, 11, 2));

    expect(find.text('جبر'), findsOneWidget);
    expect(find.text(arL10n.updatesNew), findsNothing);
  });
}
