import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/core/state/view_state.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/student_area/cubit/class_groups_cubit.dart';
import 'package:center_net/features/student_area/repository/student_data_repository.dart';
import 'package:center_net/features/students/models/student.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../groups/helpers/fake_groups_repository.dart';
import '../../students/helpers/fake_students_repository.dart';

class _FakeData implements StudentDataRepository {
  _FakeData(this.groups);

  List<Group> groups;
  int loads = 0;
  bool? lastAsGuardian;

  @override
  Future<List<Group>> loadClassGroups(
    Student s, {
    bool asGuardian = false,
  }) async {
    loads++;
    lastAsGuardian = asGuardian;
    return groups;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Group _group(String id, {int? capacity, List<String> studentIds = const []}) {
  return Group.fromMap(id, <String, dynamic>{
    'centerId': 'c1',
    'name': 'مجموعة $id',
    'teacherId': 't1',
    'createdBy': 'u1',
    'status': 'active',
    'capacity': ?capacity,
    'studentIds': studentIds,
  });
}

void main() {
  late _FakeData data;
  late FakeGroupsRepository groups;
  late Student student;

  ClassGroupsCubit make() {
    final cubit = ClassGroupsCubit(data, groups, student);
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() {
    data = _FakeData([
      _group('g1'),
      _group('g2', capacity: 1, studentIds: ['x']),
    ]);
    groups = FakeGroupsRepository();
    student = makeStudent(
      1,
      'أحمد',
      grade: 'الصف الأول الثانوي',
    ).withGroupIds(['g9']);
  });

  test('الطالب بيحمّل من غير وضع ولي الأمر، وولي الأمر بيمرّره', () async {
    final studentCubit = make();
    await studentCubit.load();
    expect(data.lastAsGuardian, isFalse);

    final guardianCubit = ClassGroupsCubit(
      data,
      groups,
      student,
      asGuardian: true,
    );
    addTearDown(guardianCubit.close);
    await guardianCubit.load();
    expect(data.lastAsGuardian, isTrue);
    expect(guardianCubit.state.view, isA<ViewSuccess<List<Group>>>());
  });

  test('بيحمّل مجموعات الصف والمسجّل فيه', () async {
    final cubit = make();
    await cubit.load();
    expect((cubit.state.view as ViewSuccess<List<Group>>).data, hasLength(2));
    expect(cubit.state.joinedIds, {'g9'});
  });

  test('مفيش مجموعات = فارغ', () async {
    data.groups = [];
    final cubit = make();
    await cubit.load();
    expect(cubit.state.view, isA<ViewEmpty<List<Group>>>());
  });

  test('الدخول بيسجّل فورًا ومن غير حد أقصى للعدد', () async {
    final cubit = make();
    await cubit.load();
    await cubit.join(data.groups[0]);

    expect(groups.calls, ['enroll:g1:${student.id}']);
    expect(cubit.state.joinedIds, {'g9', 'g1'});
    expect(cubit.state.failure, isNull);
    expect(data.loads, 2); // اتحمّلت تاني عشان الأماكن
  });

  test('المجموعة المليانة مبتتسجّلش', () async {
    final cubit = make();
    await cubit.load();
    await cubit.join(data.groups[1]);

    expect(groups.calls, isEmpty);
    expect(cubit.state.joinedIds, {'g9'});
    expect(cubit.state.failure, isNotNull);
  });

  test('الخروج بيشيل الطالب من المجموعة', () async {
    final cubit = make();
    await cubit.load();
    await cubit.leave(_group('g9'));

    expect(groups.calls, ['unenroll:g9:${student.id}']);
    expect(cubit.state.joinedIds, isEmpty);
  });

  test('فشل الكتابة بيظهر الرسالة ومبيغيّرش التسجيل', () async {
    groups.writeFailure = const Failure.permission();
    final cubit = make();
    await cubit.load();
    await cubit.join(data.groups[0]);

    expect(cubit.state.failure, const Failure.permission());
    expect(cubit.state.joinedIds, {'g9'});
    expect(cubit.state.busyId, isNull);
  });
}
