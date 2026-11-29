import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/group_requests/models/group_request.dart';
import 'package:center_net/features/group_requests/repository/group_requests_repository.dart';
import 'package:center_net/features/groups/models/group.dart';
import 'package:center_net/features/students/models/student.dart';

const String testGrade = 'الصف الثالث الثانوي';

Student makeStudent({
  String id = 's1',
  String grade = testGrade,
  List<String> groupIds = const <String>[],
}) {
  return Student.create(
    id: id,
    centerId: 'c1',
    studentNo: 1,
    fullName: 'أحمد علي',
    searchKey: 'احمد علي',
    phone: '01000000000',
    grade: grade,
    createdBy: 'u1',
    groupIds: groupIds,
  );
}

Group makeGroupIn(String id, String name, {String grade = testGrade}) {
  return Group.fromMap(id, <String, dynamic>{
    'centerId': 'c1',
    'name': name,
    'teacherId': 't1',
    'createdBy': 'u1',
    'assistantIds': <String>[],
    'grade': grade,
    'status': 'active',
  });
}

GroupRequest makeRequest(
  String studentId,
  String groupId, {
  GroupRequestStatus status = GroupRequestStatus.pending,
  DateTime? createdAt,
}) {
  return GroupRequest(
    studentId: studentId,
    groupId: groupId,
    centerId: 'c1',
    studentName: 'طالب $studentId',
    groupName: 'مجموعة $groupId',
    requestedBy: 'u1',
    status: status,
    createdAt: createdAt,
  );
}

class FakeGroupRequestsRepository implements GroupRequestsRepository {
  FakeGroupRequestsRepository({
    List<GroupRequest>? pending,
    List<GroupRequest>? mine,
    List<Group>? groups,
    this.loadFailure,
    this.writeFailure,
  })  : pending = pending ?? <GroupRequest>[],
        mine = mine ?? <GroupRequest>[],
        groups = groups ?? <Group>[];

  final List<GroupRequest> pending;
  final List<GroupRequest> mine;
  final List<Group> groups;
  Failure? loadFailure;
  Failure? writeFailure;
  final List<String> calls = <String>[];

  @override
  Future<List<GroupRequest>> loadPending() async {
    calls.add('loadPending');
    if (loadFailure != null) throw loadFailure!;
    return List<GroupRequest>.of(pending);
  }

  @override
  Future<void> approve(GroupRequest request) async {
    calls.add('approve:${request.id}');
    if (writeFailure != null) throw writeFailure!;
  }

  @override
  Future<void> reject(GroupRequest request) async {
    calls.add('reject:${request.id}');
    if (writeFailure != null) throw writeFailure!;
  }

  @override
  Future<List<GroupRequest>> loadForStudent(Student student) async {
    calls.add('loadForStudent');
    if (loadFailure != null) throw loadFailure!;
    return List<GroupRequest>.of(mine);
  }

  @override
  Future<List<Group>> loadAvailableGroups(Student student) async {
    calls.add('loadAvailable');
    if (loadFailure != null) throw loadFailure!;
    return List<Group>.of(groups);
  }

  @override
  Future<void> request(Student student, Group group) async {
    calls.add('request:${group.id}');
    if (writeFailure != null) throw writeFailure!;
    mine.removeWhere((r) => r.groupId == group.id);
    mine.add(makeRequest(student.id, group.id));
  }

  @override
  Future<void> cancel(GroupRequest request) async {
    calls.add('cancel:${request.id}');
    if (writeFailure != null) throw writeFailure!;
    mine.removeWhere((r) => r.groupId == request.groupId);
    mine.add(
      makeRequest(
        request.studentId,
        request.groupId,
        status: GroupRequestStatus.cancelled,
      ),
    );
  }
}
