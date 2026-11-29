import '../groups/models/group.dart';
import '../students/models/student.dart';

/// مسار شاشة تفاصيل غياب طالب + الداتا اللي بتتبعت لها.
abstract final class StudentAbsenceRoute {
  static const String path = '/teacher/student-absence';
}

class StudentAbsenceArgs {
  const StudentAbsenceArgs({required this.group, required this.student});

  final Group group;
  final Student student;
}