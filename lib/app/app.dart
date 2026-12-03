import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'settings/app_settings.dart';

/// جذر التطبيق: عربي/إنجليزي (RTL/LTR تلقائي حسب اللغة) وفاتح/داكن.
/// مفيش أي اعتماد على Firebase هنا عشان يفضل قابل للاختبار من غير تهيئة
/// (التهيئة في main.dart).
class CenterNetApp extends StatefulWidget {
  const CenterNetApp({super.key, this.router, this.settings});

  /// للاختبار. الافتراضي: الـ router الحقيقي.
  final GoRouter? router;

  /// للاختبار. الافتراضي: cubit جديد بيقرا الاختيار المحفوظ.
  final AppSettingsCubit? settings;

  @override
  State<CenterNetApp> createState() => _CenterNetAppState();
}

class _CenterNetAppState extends State<CenterNetApp> {
  late final GoRouter _router = widget.router ?? buildRouter();
  late final AppSettingsCubit _settings =
      widget.settings ?? (AppSettingsCubit()..load());

  final ThemeData _lightTheme = AppTheme.light();
  final ThemeData _darkTheme = AppTheme.dark();

  @override
  void dispose() {
    if (widget.router == null) _router.dispose();
    if (widget.settings == null) _settings.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppSettingsCubit>.value(
      value: _settings,
      child: BlocBuilder<AppSettingsCubit, AppSettings>(
        builder: (context, settings) {
          return MaterialApp.router(
            title: 'CenterNet',
            debugShowCheckedModeBanner: false,
            theme: _lightTheme,
            darkTheme: _darkTheme,
            themeMode: settings.themeMode,
            // تبديل فاتح/داكن فوري: من غير lerp للثيم كله على كل فريم
            // (كان بيبان كلاج بسيط على الشاشات التقيلة).
            themeAnimationDuration: Duration.zero,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
