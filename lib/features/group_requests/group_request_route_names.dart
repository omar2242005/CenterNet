/// أسماء مسارات طلبات التسجيل في المجموعات.
abstract final class GroupRequestRoutes {
  /// شاشة الأدمن: الطلبات المعلّقة (قبول/رفض).
  static const String admin = '/group-requests';

  /// شاشة الطالب/ولي الأمر: طلب تسجيل في مجموعة. بياخد `extra: Student`.
  static const String join = '/child/join-group';
}
