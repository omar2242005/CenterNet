import 'package:center_net/app/route_guard.dart';
import 'package:center_net/app/session_role.dart';
import 'package:center_net/features/centers/center_route_names.dart';
import 'package:center_net/features/home/home_route_names.dart';
import 'package:center_net/features/home/models/home_destination.dart';
import 'package:flutter_test/flutter_test.dart';

String? g(String location, HomeDestination? role) => guardRoute(
  location: location,
  signedIn: true,
  emailVerified: true,
  role: role,
);

void main() {
  test('شاشة الاختيار متاحة للمعلم والطالب وقت الاختيار والتبديل', () {
    for (final r in [
      HomeDestination.chooseCenter,
      HomeDestination.teacher,
      HomeDestination.student,
    ]) {
      expect(g(CenterRoutes.choose, r), isNull, reason: '$r');
    }
  });

  test('الأدمن والمساعد وولي الأمر يتحوّلوا لرئيسيتهم', () {
    expect(g(CenterRoutes.choose, HomeDestination.admin), HomeRoutes.admin);
    expect(
      g(CenterRoutes.choose, HomeDestination.assistant),
      HomeRoutes.assistant,
    );
    expect(
      g(CenterRoutes.choose, HomeDestination.guardian),
      HomeRoutes.guardian,
    );
  });

  test('وقت الاختيار أي شاشة تانية بتتحوّل لشاشة الاختيار', () {
    expect(
      g(HomeRoutes.teacher, HomeDestination.chooseCenter),
      CenterRoutes.choose,
    );
  });

  test('الحساب المعطّل يقدر يفتح الاختيار عشان يبدّل لسنتر تاني', () {
    expect(g(CenterRoutes.choose, HomeDestination.inactive), isNull);
    expect(g(CenterRoutes.choose, HomeDestination.noAccess), isNull);
  });

  test('SessionRole: تأكيد السنتر بيتمسح مع الخروج', () {
    final s = SessionRole()
      ..set(HomeDestination.student)
      ..confirmCenter();
    expect(s.centerConfirmed, isTrue);
    s.clear();
    expect(s.centerConfirmed, isFalse);
    expect(s.value, isNull);
  });
}
