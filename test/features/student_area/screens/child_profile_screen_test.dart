import 'package:center_net/app/di.dart';
import 'package:center_net/app/session_role.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/home/models/home_destination.dart';
import 'package:center_net/features/student_area/repository/student_data_repository.dart';
import 'package:center_net/features/student_area/screens/child_profile_screen.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../../groups/helpers/fake_groups_repository.dart';
import '../../students/helpers/fake_students_repository.dart';

class _FakeData implements StudentDataRepository {
  @override
  Future<List<Group>> loadGroups(Student s) async => [
    makeGroup('g1', 'جبر'),
    makeGroup('g2', 'فيزياء متقدمة لسنة تالتة'),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    sl.registerSingleton<SessionRole>(
      SessionRole()..set(HomeDestination.guardian),
    );
    sl.registerSingleton<StudentDataRepository>(_FakeData());
  });

  tearDown(() async => sl.reset());

  testWidgets('كروت المجموعات بعرض الشاشة كله مهما كان طول الاسم', (t) async {
    await t.pumpApp(ChildProfileScreen(student: makeStudent(1, 'أحمد')));
    await t.pumpAndSettle();

    final cards = find.ancestor(
      of: find.text('جبر'),
      matching: find.byType(Card),
    );
    final other = find.ancestor(
      of: find.text('فيزياء متقدمة لسنة تالتة'),
      matching: find.byType(Card),
    );
    final w1 = t.getSize(cards.first).width;
    final w2 = t.getSize(other.first).width;
    expect(w1, w2);
    // نفس عرض كارت البيانات الأول (عرض الشاشة ناقص الهوامش).
    final info = t.getSize(find.byType(Card).first).width;
    expect(w1, info);
  });
}
