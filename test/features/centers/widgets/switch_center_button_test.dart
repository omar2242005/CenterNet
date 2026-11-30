import 'package:center_net/app/di.dart';
import 'package:center_net/features/centers/models/user_centers.dart';
import 'package:center_net/features/centers/repository/my_centers_repository.dart';
import 'package:center_net/features/centers/widgets/add_center_button.dart';
import 'package:center_net/features/centers/widgets/switch_center_button.dart';
import 'package:center_net/features/linking/link_route_names.dart';
import 'package:center_net/features/staff/staff_route_names.dart';
import 'package:center_net/core/theme/app_theme.dart';
import 'package:center_net/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../helpers/fake_my_centers_repository.dart';

void main() {
  tearDown(() => sl.reset());

  testWidgets('بيظهر لو الحساب في أكتر من سنتر', (tester) async {
    sl.registerSingleton<MyCentersRepository>(
      FakeMyCentersRepository(
        centers: const [
          MyCenter(id: 'a', name: 'أ'),
          MyCenter(id: 'b', name: 'ب'),
        ],
        currentId: 'a',
      ),
    );
    await tester.pumpApp(const SwitchCenterButton());
    await tester.pumpAndSettle();
    expect(find.text(arL10n.switchCenterAction), findsOneWidget);
  });

  testWidgets('مبيظهرش لو سنتر واحد', (tester) async {
    sl.registerSingleton<MyCentersRepository>(
      FakeMyCentersRepository(
        centers: const [MyCenter(id: 'a', name: 'أ')],
        currentId: 'a',
      ),
    );
    await tester.pumpApp(const SwitchCenterButton());
    await tester.pumpAndSettle();
    expect(find.text(arL10n.switchCenterAction), findsNothing);
  });

  testWidgets('مبيكسرش لو الـ repository مش مسجّل', (tester) async {
    await tester.pumpApp(const SwitchCenterButton());
    await tester.pumpAndSettle();
    expect(find.text(arL10n.switchCenterAction), findsNothing);
  });

  group('إضافة سنتر', () {
    void single() => sl.registerSingleton<MyCentersRepository>(
      FakeMyCentersRepository(
        centers: const [MyCenter(id: 'a', name: 'أ')],
        currentId: 'a',
      ),
    );

    test('وجهة الإضافة حسب نوع الحساب', () {
      expect(addCenterRoute('teacher'), StaffRoutes.join);
      expect(addCenterRoute('student'), LinkRoutes.enter);
      for (final t in ['assistant', 'admin', 'guardian', 'staff', null]) {
        expect(addCenterRoute(t), isNull, reason: '$t');
      }
    });

    for (final t in ['teacher', 'student']) {
      testWidgets('$t بسنتر واحد: إضافة ظاهرة، وتبديل مخفي', (tester) async {
        single();
        await tester.pumpApp(SwitchCenterButton(accountType: t));
        await tester.pumpAndSettle();
        expect(find.text(arL10n.addCenterAction), findsOneWidget);
        expect(find.text(arL10n.switchCenterAction), findsNothing);
      });
    }

    testWidgets('بسنترين: تبديل وإضافة مع بعض', (tester) async {
      sl.registerSingleton<MyCentersRepository>(
        FakeMyCentersRepository(
          centers: const [
            MyCenter(id: 'a', name: 'أ'),
            MyCenter(id: 'b', name: 'ب'),
          ],
          currentId: 'a',
        ),
      );
      await tester.pumpApp(const SwitchCenterButton(accountType: 'teacher'));
      await tester.pumpAndSettle();
      expect(find.text(arL10n.addCenterAction), findsOneWidget);
      expect(find.text(arL10n.switchCenterAction), findsOneWidget);
    });

    for (final t in ['assistant', 'admin', 'guardian', null]) {
      testWidgets('$t: مفيش زرار إضافة', (tester) async {
        single();
        await tester.pumpApp(SwitchCenterButton(accountType: t));
        await tester.pumpAndSettle();
        expect(find.text(arL10n.addCenterAction), findsNothing);
      });
    }

    testWidgets('بدون accountType (الحساب المعطّل) مفيش إضافة', (tester) async {
      single();
      await tester.pumpApp(const SwitchCenterButton());
      await tester.pumpAndSettle();
      expect(find.text(arL10n.addCenterAction), findsNothing);
    });

    for (final c in [
      ('teacher', StaffRoutes.join),
      ('student', LinkRoutes.enter),
    ]) {
      testWidgets('${c.$1}: الضغط يفتح ${c.$2}', (tester) async {
        single();
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  Scaffold(body: SwitchCenterButton(accountType: c.$1)),
            ),
            GoRoute(
              path: c.$2,
              builder: (_, _) => const Scaffold(body: Text('TARGET')),
            ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(arL10n.addCenterAction));
        await tester.pumpAndSettle();
        expect(find.text('TARGET'), findsOneWidget);
      });
    }
  });
}
