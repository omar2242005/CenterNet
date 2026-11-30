import 'package:center_net/app/app.dart';
import 'package:center_net/app/settings/app_settings.dart';
import 'package:center_net/core/theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('تبديل المظهر بيتطبق في أول فريم من غير أنيميشن', (t) async {
    final settings = AppSettingsCubit();
    addTearDown(settings.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Text(
              'x',
              style: TextStyle(color: context.palette.background),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await t.pumpWidget(CenterNetApp(router: router, settings: settings));
    await t.pump();
    Color bg() => t.widget<Text>(find.text('x')).style!.color!;
    expect(bg(), AppPalette.light.background);

    await settings.setThemeMode(ThemeMode.dark);
    // فريم واحد بس، من غير ما نعدّي أي وقت.
    await t.pump();
    expect(bg(), AppPalette.dark.background);
    expect(
      t.widget<MaterialApp>(find.byType(MaterialApp)).themeAnimationDuration,
      Duration.zero,
    );
  });
}
