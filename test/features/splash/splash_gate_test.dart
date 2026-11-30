import 'dart:async';

import 'package:center_net/app/route_guard.dart';
import 'package:center_net/app/router.dart';
import 'package:center_net/features/splash/splash_gate.dart';
import 'package:center_net/features/splash/splash_screen.dart';
import 'package:center_net/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _localization = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

Widget _app(Widget child, {Brightness brightness = Brightness.light}) {
  return MediaQuery(
    data: MediaQueryData(platformBrightness: brightness),
    child: MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: _localization,
      home: child,
    ),
  );
}

/// بيعرض الشاشة ويستنى فك الصورة (async حقيقي) قبل ما الحركة تبدأ.
Future<void> _pump(WidgetTester t, Widget w) async {
  await t.pumpWidget(w);
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await t.pump();
}

Color _bg(WidgetTester t) =>
    t.widget<Scaffold>(find.byType(Scaffold)).backgroundColor!;

ScaleTransition _logoScale(WidgetTester t) => t.widget<ScaleTransition>(
  find
      .ancestor(of: find.byType(Image), matching: find.byType(ScaleTransition))
      .first,
);

FadeTransition _logoFade(WidgetTester t) => t.widget<FadeTransition>(
  find
      .ancestor(of: find.byType(Image), matching: find.byType(FadeTransition))
      .first,
);

void main() {
  testWidgets('أول فريم: الرمز ظاهر بمقاس النيتيف وفي النص', (t) async {
    await _pump(t, _app(SplashScreen(onDone: () {})));
    expect(t.widget<Image>(find.byType(Image)).width, kSplashLogoSize);
    expect(_logoScale(t).scale.value, 1.0);
    expect(_logoFade(t).opacity.value, 1.0);
    expect(t.getCenter(find.byType(Image)), t.getCenter(find.byType(Scaffold)));
    await t.pumpAndSettle();
  });

  testWidgets('لون الخلفية بيتبع مظهر الجهاز (زي النيتيف)', (t) async {
    await _pump(t, _app(SplashScreen(onDone: () {})));
    expect(_bg(t), const Color(0xFFF8FAFC));
    await t.pumpAndSettle();
    await _pump(
      t,
      _app(SplashScreen(onDone: () {}), brightness: Brightness.dark),
    );
    expect(_bg(t), const Color(0xFF0B1220));
    await t.pumpAndSettle();
  });

  testWidgets('ثبات ثم تكبير يملا الشاشة ثم تلاشي، وonDone مرة واحدة', (
    t,
  ) async {
    var n = 0;
    await _pump(t, _app(SplashScreen(onDone: () => n++)));
    // في فترة الثبات (500ms) الرمز لسه بحجمه.
    await t.pump(const Duration(milliseconds: 400));
    expect(_logoScale(t).scale.value, 1.0);
    // بعد بدء التكبير.
    await t.pump(const Duration(milliseconds: 400));
    final mid = _logoScale(t).scale.value;
    expect(mid, greaterThan(1.0));
    expect(n, 0);
    await t.pump(const Duration(milliseconds: 400));
    expect(n, 1);
    // 192dp * 10 أكبر من أي شاشة موبايل، والرمز اختفى.
    expect(_logoScale(t).scale.value * kSplashLogoSize, greaterThan(1500));
    expect(_logoFade(t).opacity.value, 0.0);
    await t.pumpAndSettle();
    expect(n, 1);
  });

  testWidgets('الحركة بتشتغل حتى لو الجهاز قافل الأنيميشن', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    var n = 0;
    await _pump(t, _app(SplashScreen(onDone: () => n++)));
    await t.pump(const Duration(milliseconds: 300));
    // لو الحركة اتقفلت كانت خلصت فورًا وn = 1.
    expect(n, 0);
    await t.pump(const Duration(milliseconds: 100));
    final name = t.widget<FadeTransition>(find.byType(FadeTransition).last);
    expect(name.opacity.value, greaterThan(0.0));
    await t.pump(const Duration(seconds: 1));
    expect(n, 1);
  });

  testWidgets('بيستنى الـ init حتى بعد ما الحركة تخلص', (t) async {
    final done = Completer<void>();
    await _pump(
      t,
      _app(
        SplashGate(init: () => done.future, next: (_) => const Text('next')),
      ),
    );
    await t.pump(const Duration(seconds: 2));
    expect(find.text('next'), findsNothing);
    expect(find.byType(SplashScreen), findsOneWidget);
    done.complete();
    await t.pump();
    await t.pump();
    expect(find.text('next'), findsOneWidget);
  });

  testWidgets('بيستنى الحركة حتى لو الـ init خلص بدري', (t) async {
    await _pump(
      t,
      _app(SplashGate(init: () async {}, next: (_) => const Text('next'))),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('next'), findsNothing);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('next'), findsOneWidget);
  });

  testWidgets('فشل الـ init بيعرض إعادة المحاولة وبعدين ينجح', (t) async {
    var calls = 0;
    await _pump(
      t,
      _app(
        SplashGate(
          init: () async {
            calls++;
            if (calls == 1) throw StateError('x');
          },
          next: (_) => const Text('next'),
        ),
      ),
    );
    await t.pump();
    expect(find.byIcon(Icons.refresh), findsOneWidget);
    await t.tap(find.byIcon(Icons.refresh));
    await t.pump();
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(calls, 2);
    expect(find.text('next'), findsOneWidget);
  });

  for (final signedIn in [false, true]) {
    testWidgets('السبلاش أول شاشة في cold start (مسجّل دخول: $signedIn)', (
      t,
    ) async {
      final router = buildRouter(
        splashBuilder: (_) =>
            SplashGate(init: () async {}, next: (_) => const Text('next')),
        redirect: (context, state) => guardRoute(
          location: state.matchedLocation,
          signedIn: signedIn,
          emailVerified: true,
          role: null,
        ),
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        MaterialApp.router(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: _localization,
          routerConfig: router,
        ),
      );
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('next'), findsNothing);
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await t.pumpAndSettle();
    });
  }
}
