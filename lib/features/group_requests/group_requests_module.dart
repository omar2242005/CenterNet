import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../students/models/student.dart';
import 'group_request_route_names.dart';
import 'repository/group_requests_repository.dart';
import 'screens/group_requests_admin_screen.dart';
import 'screens/join_group_screen.dart';

/// سطر الـ DI بتاع الـ feature.
void registerGroupRequests(GetIt g) {
  g.registerLazySingleton<GroupRequestsRepository>(
    () => GroupRequestsRepository(g<FirebaseAuth>(), g<FirebaseFirestore>()),
  );
}

/// سطر الـ router بتاع الـ feature: شاشة الأدمن وشاشة الطالب/ولي الأمر.
final List<RouteBase> groupRequestRoutes = <RouteBase>[
  GoRoute(
    path: GroupRequestRoutes.admin,
    builder: (context, state) => const GroupRequestsAdminScreen(),
  ),
  GoRoute(
    path: GroupRequestRoutes.join,
    builder: (context, state) {
      final s = state.extra;
      if (s is! Student) return const Scaffold(body: SizedBox.shrink());
      return JoinGroupScreen(student: s);
    },
  ),
];
