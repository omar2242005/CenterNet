import 'package:center_net/app/di.dart';
import 'package:center_net/app/session_role.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/groups/repository/groups_repository.dart';
import 'package:center_net/features/home/models/home_destination.dart';
import 'package:center_net/features/student_area/repository/student_data_repository.dart';
import 'package:center_net/features/student_area/screens/class_groups_screen.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../../groups/helpers/fake_groups_repository.dart';
import '../../students/helpers/fake_students_repository.dart';

class _FakeData implements StudentDataRepository {
  _FakeData(this.groups);

  final List<Group> groups;

  @override
  Future<List<Group>> loadClassGroups(
    Student s, {
    bool asGuardian = false,
  }) async => groups;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Group _group(String id, {int? capacity, List<String> studentIds = const []}) {
  return Group.fromMap(id, <String, dynamic>{
    'centerId': 'c1',
    'name': 'مجموعة $id',
    'teacherId': 't1',
    'teacherName': 'أ. محمد',
    'createdBy': 'u1',
    'status': 'active',
    'monthlyFee': 45000,
    'capacity': ?capacity,
    'studentIds': studentIds,
    'slots': [
      {'weekday': 4, 'startMinutes': 1020, 'durationMinutes': 90},
    ],
  });
}

void main() {
  late FakeGroupsRepository groups;

  Future<void> pump(WidgetTester tester, HomeDestination role) async {
    sl.registerSingleton<SessionRole>(SessionRole()..set(role));
    sl.registerSingleton<StudentDataRepository>(
      _FakeData([
        _group('g1', capacity: 10, studentIds: ['a']),
        _group('g2', capacity: 1, studentIds: ['x']),
      ]),
    );
    groups = FakeGroupsRepository();
    sl.registerSingleton<GroupsRepository>(groups);
    final student = makeStudent(1, 'أحمد', grade: 'الصف الأول الثانوي');
    await tester.pumpApp(ClassGroupsScreen(student: student));
    await tester.pumpAndSettle();
  }

  tearDown(() async => sl.reset());

  testWidgets('بيعرض الاسم والمعلم والسعر والمقاعد', (tester) async {
    await pump(tester, HomeDestination.student);
    expect(find.text('مجموعة g1'), findsOneWidget);
    expect(find.text(arL10n.classGroupTeacher('أ. محمد')), findsWidgets);
    expect(find.text(arL10n.classGroupSeats(1, 10)), findsOneWidget);
    expect(find.textContaining('450'), findsWidgets);
  });

  testWidgets('الطالب بيدخل المجموعة والمليانة معطّلة', (tester) async {
    await pump(tester, HomeDestination.student);
    expect(find.text(arL10n.classGroupFull), findsOneWidget);

    await tester.tap(find.text(arL10n.classGroupJoin));
    await tester.pumpAndSettle();
    expect(groups.calls, contains(startsWith('enroll:g1:')));
  });

  testWidgets('ولي الأمر بيشوف من غير أزرار دخول', (tester) async {
    await pump(tester, HomeDestination.guardian);
    expect(find.text('مجموعة g1'), findsOneWidget);
    expect(find.text(arL10n.classGroupJoin), findsNothing);
  });
}
