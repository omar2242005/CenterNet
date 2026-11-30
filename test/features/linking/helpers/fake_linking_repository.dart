import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/linking/models/invite_code.dart';
import 'package:center_net/features/linking/models/linked_student.dart';
import 'package:center_net/features/linking/models/student_link.dart';
import 'package:center_net/features/linking/repository/linking_repository.dart';
import 'package:center_net/features/students/models/student.dart';

import '../../students/helpers/fake_students_repository.dart';

/// ربط وهمي في الذاكرة للاختبارات.
class FakeLinkingRepository implements LinkingRepository {
  FakeLinkingRepository({
    this.failure,
    List<LinkedStudent>? linked,
    List<StudentLink>? studentLinks,
  })  : linked = linked ?? <LinkedStudent>[],
        studentLinks = studentLinks ?? <StudentLink>[];

  /// لو مش null كل العمليات بترميه.
  Failure? failure;
  final List<LinkedStudent> linked;

  /// (أدمن) الروابط النشطة للطالب اللي بتتحمّل في [loadLinksForStudent].
  final List<StudentLink> studentLinks;

  /// بيفشّل [loadLinksForStudent] بس.
  Failure? loadLinksFailure;

  /// بيفشّل [unlink] بس.
  Failure? unlinkFailure;

  final List<String> redeemedCodes = <String>[];
  final List<String> redeemedGrades = <String>[];
  final List<StudentLink> unlinked = <StudentLink>[];

  /// سجل الاستدعاءات.
  final List<String> calls = <String>[];

  @override
  Future<void> redeem(
    String raw, {
    required LinkKind expected,
    String grade = '',
  }) async {
    if (failure != null) throw failure!;
    redeemedCodes.add(raw);
    redeemedGrades.add(grade);
  }

  @override
  Future<List<LinkedStudent>> loadMyStudents() async {
    if (failure != null) throw failure!;
    return List<LinkedStudent>.of(linked);
  }

  @override
  Future<List<StudentLink>> loadLinksForStudent(Student student) async {
    calls.add('loadLinksForStudent');
    if (failure != null) throw failure!;
    if (loadLinksFailure != null) throw loadLinksFailure!;
    return studentLinks
        .where((l) => l.studentId == student.id && l.isActive)
        .toList();
  }

  @override
  Future<void> unlink(StudentLink link) async {
    if (failure != null) throw failure!;
    if (unlinkFailure != null) throw unlinkFailure!;
    unlinked.add(link);
    linked.removeWhere((l) => l.link.id == link.id);
    studentLinks.removeWhere((l) => l.id == link.id);
  }

  @override
  Future<InviteCode> issueStudentCode() async {
    if (failure != null) throw failure!;
    return InviteCode.student(
      id: 'ABCDEFGH',
      centerId: 'c1',
      createdBy: 'admin1',
      studentNo: 7,
      now: DateTime(2026, 11, 1),
    );
  }

  @override
  Future<InviteCode> issueGuardianCode(Student student, String relation) async {
    if (failure != null) throw failure!;
    return InviteCode.guardian(
      id: 'ABCDEFGH',
      centerId: student.centerId,
      createdBy: 'admin1',
      studentId: student.id,
      relation: relation,
      now: DateTime(2026, 11, 1),
    );
  }

}

/// طالب مربوط جاهز للاختبار.
LinkedStudent makeLinked(int no, {LinkKind kind = LinkKind.guardian}) {
  final student = makeStudent(no, 'طالب $no');
  return LinkedStudent(
    link: StudentLink.create(
      centerId: student.centerId,
      uid: 'u1',
      studentId: student.id,
      kind: kind,
      relation: kind == LinkKind.guardian ? 'أب' : null,
    ),
    student: student,
  );
}

/// رابط نشط لطالب `s{studentNo}` بحساب `uid` (للاختبار).
StudentLink makeLink(
  String uid, {
  int studentNo = 1,
  LinkKind kind = LinkKind.guardian,
  String? relation,
  String? userName,
  String? userPhone,
}) {
  return StudentLink.create(
    centerId: 'c1',
    uid: uid,
    studentId: 's$studentNo',
    kind: kind,
    relation: kind == LinkKind.guardian ? (relation ?? 'أب') : null,
    userName: userName,
    userPhone: userPhone,
  );
}
