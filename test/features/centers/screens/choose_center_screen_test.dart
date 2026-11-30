import 'package:center_net/app/di.dart';
import 'package:center_net/app/session_role.dart';
import 'package:center_net/core/theme/app_theme.dart';
import 'package:center_net/features/auth/auth_route_names.dart';
import 'package:center_net/features/centers/models/user_centers.dart';
import 'package:center_net/features/centers/repository/my_centers_repository.dart';
import 'package:center_net/features/centers/screens/choose_center_screen.dart';
import 'package:center_net/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/pump_app.dart';
import '../helpers/fake_my_centers_repository.dart';

void main() {
  late FakeMyCentersRepository repo;
  late SessionRole session;

  setUp(() {
    repo = FakeMyCentersRepository(
      centers: const [
        MyCenter(id: 'a', name: 'مركز النور'),
        MyCenter(id: 'b', name: 'مركز الأمل'),
        MyCenter(id: 'c', name: ''),
      ],
      currentId: 'a',
    );
    session = SessionRole();
    sl.registerSingleton<MyCentersRepository>(repo);
    sl.registerSingleton<SessionRole>(session);
  });

  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester) {
    final router = GoRouter(
      initialLocation: '/choose',
      routes: [
        GoRoute(path: '/choose', builder: (_, _) => const ChooseCenterScreen()),
        GoRoute(
          path: AuthRoutes.signedIn,
          builder: (_, _) => const Scaffold(body: Text('GATE')),
        ),
      ],
    );
    return tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    );
  }

  testWidgets('بتعرض السناتر واسم بديل للسنتر من غير اسم وعلامة الحالي', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('مركز النور'), findsOneWidget);
    expect(find.text('مركز الأمل'), findsOneWidget);
    expect(find.text(arL10n.chooseCenterUnnamed), findsOneWidget);
    expect(find.text(arL10n.chooseCenterCurrent), findsOneWidget);
  });

  testWidgets('الضغط على سنتر بيختاره ويأكّد الجلسة ويرجع للـ gate', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(session.centerConfirmed, isFalse);
    await tester.tap(find.text('مركز الأمل'));
    await tester.pumpAndSettle();
    expect(repo.selected, ['b']);
    expect(session.centerConfirmed, isTrue);
    expect(find.text('GATE'), findsOneWidget);
  });

  testWidgets('زرار إضافة سنتر بيظهر للمعلم والطالب بس', (tester) async {
    for (final t in ['teacher', 'student']) {
      repo.accountType = t;
      await pump(tester);
      await tester.pumpAndSettle();
      expect(find.text(arL10n.addCenterAction), findsOneWidget, reason: t);
    }
    for (final t in ['guardian', 'assistant', null]) {
      repo.accountType = t;
      await pump(tester);
      await tester.pumpAndSettle();
      expect(find.text(arL10n.addCenterAction), findsNothing, reason: '$t');
    }
  });
}
