import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/admin/admin_module.dart';
import '../features/assistant/assistant_module.dart';
import '../features/auth/auth_module.dart';
import '../features/centers/centers_module.dart';
import '../features/grades/grades_module.dart';
import '../features/group_requests/group_requests_module.dart';
import '../features/groups/groups_module.dart';
import '../features/home/home_module.dart';
import '../features/linking/linking_module.dart';
import '../features/staff/staff_module.dart';
import '../features/student_area/student_area_module.dart';
import '../features/teacher/teacher_module.dart';

/// أسماء المسارات في مكان واحد.
abstract final class AppRoutes {
  static const String splash = '/';
}

/// كل feature بتضيف سطرها هنا (سطر واحد لكل feature).
final List<RouteBase> featureRoutes = <RouteBase>[
  ...authRoutes,
  ...homeRoutes,
  ...adminRoutes,
  ...centerRoutes,
  ...staffRoutes,
  ...groupRoutes,
  ...groupRequestRoutes,
  ...gradeRoutes,
  ...assistantRoutes,
  ...teacherRoutes,
  ...linkingRoutes,
  ...studentAreaRoutes,
];

/// [routes] للاختبار بس. الافتراضي هو [featureRoutes].
/// [splashBuilder]: شاشة البداية. الافتراضي نص ثابت (عشان الاختبارات من غير Firebase)،
/// و main.dart بيبعت AuthGateScreen.
GoRouter buildRouter({
  List<RouteBase>? routes,
  String initialLocation = AppRoutes.splash,
  WidgetBuilder? splashBuilder,
  GoRouterRedirect? redirect,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: redirect,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) =>
            splashBuilder?.call(context) ??
            const Scaffold(body: Center(child: Text('أهلاً بك في CenterNet'))),
      ),
      ...(routes ?? featureRoutes),
    ],
  );
}