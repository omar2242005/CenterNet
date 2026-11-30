import '../features/home/models/home_destination.dart';

/// آخر وجهة حدّدها الـ HomeGate للمستخدم الحالي (في الذاكرة بس).
/// الـ redirect بيقراها متزامنة. للتوجيه فقط، مفيش صلاحية بتيجي منها.
class SessionRole {
  HomeDestination? _value;
  bool _centerConfirmed = false;

  HomeDestination? get value => _value;

  /// المستخدم اختار سنتره في الجلسة دي (أو مفيش حاجة يختار منها). الحساب اللي
  /// في أكتر من سنتر بيشوف شاشة الاختيار مرة بعد كل تسجيل دخول.
  bool get centerConfirmed => _centerConfirmed;

  void set(HomeDestination destination) => _value = destination;

  void confirmCenter() => _centerConfirmed = true;

  void clear() {
    _value = null;
    _centerConfirmed = false;
  }
}
