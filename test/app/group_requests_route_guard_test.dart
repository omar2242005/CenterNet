import 'package:center_net/app/route_guard.dart';
import 'package:center_net/features/group_requests/group_request_route_names.dart';
import 'package:center_net/features/home/home_route_names.dart';
import 'package:center_net/features/home/models/home_destination.dart';
import 'package:flutter_test/flutter_test.dart';

String? g(String location, {HomeDestination? role}) => guardRoute(
      location: location,
      signedIn: true,
      emailVerified: true,
      role: role,
    );

void main() {
  group('حراسة مسارات طلبات التسجيل في المجموعات', () {
    test('شاشة الأدمن للأدمن بس', () {
      expect(g(GroupRequestRoutes.admin, role: HomeDestination.admin), isNull);
      expect(
        g(GroupRequestRoutes.admin, role: HomeDestination.student),
        HomeRoutes.student,
      );
      expect(
        g(GroupRequestRoutes.admin, role: HomeDestination.teacher),
        HomeRoutes.teacher,
      );
    });

    test('شاشة الطلب للطالب وولي الأمر بس', () {
      expect(g(GroupRequestRoutes.join, role: HomeDestination.student), isNull);
      expect(
        g(GroupRequestRoutes.join, role: HomeDestination.guardian),
        isNull,
      );
      expect(
        g(GroupRequestRoutes.join, role: HomeDestination.teacher),
        HomeRoutes.teacher,
      );
      expect(
        g(GroupRequestRoutes.join, role: HomeDestination.admin),
        HomeRoutes.admin,
      );
    });
  });
}
