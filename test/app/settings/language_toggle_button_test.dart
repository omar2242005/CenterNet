import 'package:center_net/app/settings/app_settings.dart';
import 'package:center_net/app/settings/language_toggle_button.dart';
import 'package:center_net/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(AppSettingsCubit? cubit) {
  Widget home = const Scaffold(body: Center(child: LanguageToggleButton()));
  if (cubit != null) {
    home = BlocProvider<AppSettingsCubit>.value(value: cubit, child: home);
  }
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('عربي: بيعرض EN ويبدّل للإنجليزي وبعدين يرجع', (t) async {
    final cubit = AppSettingsCubit();
    addTearDown(cubit.close);
    await t.pumpWidget(_app(cubit));

    expect(find.text('EN'), findsOneWidget);
    await t.tap(find.text('EN'));
    await t.pump();
    expect(cubit.state.locale.languageCode, 'en');
    expect(find.text('ع'), findsOneWidget);

    await t.tap(find.text('ع'));
    await t.pump();
    expect(cubit.state.locale.languageCode, 'ar');
  });

  testWidgets('من غير cubit بيختفي', (t) async {
    await t.pumpWidget(_app(null));
    expect(find.byType(TextButton), findsNothing);
  });
}
