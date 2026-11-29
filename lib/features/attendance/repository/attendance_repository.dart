import '../../sessions/models/session.dart';
import '../../students/models/student.dart';
import '../models/attendance.dart';

/// قراءات الحضور المشتركة: سجلات جلسة، وطلاب مجموعة، وسياق الموظف
/// (السنتر والحصة). الكتابة (المسح والمزامنة) في `features/scan`.
///
/// الشاشات اللي بتستخدمه: قائمة الحضور وتفاصيل الحصة عند المساعد، وقايمة
/// الغياب عند المعلم. مفيش دور مخصوص هنا.
abstract class AttendanceRepository {
  /// سنتر المستخدم الحالي من `users/{uid}.centerId`.
  /// [Failure.permission] لو الحساب لسه ما اتربطش بسنتر.
  Future<String> currentCenterId();

  /// جلسة واحدة بالـ id (من سنتر المستخدم). [Failure.notFound] لو مش موجودة.
  Future<Session> sessionById(String sessionId);

  /// طلاب مجموعة كاملين (نشطين ومؤرشفين) — للأسماء والأكواد في قائمة
  /// الحضور. الأرشفة بيفلترها اللي بيحسب الملخص. بتتقرا زي [groupStudentIds].
  Future<List<Student>> groupStudents(String centerId, String groupId);

  /// ids الطلاب النشطين في مجموعة. بتتقرا من `studentIds` على مستند المجموعة
  /// وبعدين get لكل طالب (الموظف مبقاش يعمل list على الطلاب).
  Future<Set<String>> groupStudentIds(String centerId, String groupId);

  /// سجلات حضور جلسة واحدة بكل حالاتها (حاضر/متأخر/بعذر/ملغي). الفلترة
  /// والدمج مسؤولية AttendanceMerger. persistence مفعّل، فالقراءة بتشمل
  /// الكاش المحلي لما الشبكة مقطوعة.
  Future<List<Attendance>> sessionAttendance(String centerId, String sessionId);

  /// إلغاء حضور موجود: update لحقول الإلغاء بس مع سبب إجباري (1..300 حرف).
  /// مفيش حذف نهائي، والـ Rules بترفض أي حقل تاني.
  Future<void> voidAttendance({
    required String centerId,
    required String attendanceId,
    required String reason,
  });

  /// تحويل حضور من طالب لطالب تاني في نفس الحصة: إلغاء السجل القديم بسبب،
  /// وإنشاء حضور يدوي للطالب الصح — الاتنين في batch واحد (أونلاين بس).
  Future<void> transferAttendance({
    required String centerId,
    required String sessionId,
    required String fromStudentId,
    required String toStudentId,
    required String reason,
  });
}
