import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// إعدادات العرض اللي المستخدم بيختارها: اللغة والمظهر.
class AppSettings {
  const AppSettings({
    this.locale = const Locale('ar'),
    this.themeMode = ThemeMode.light,
  });

  final Locale locale;
  final ThemeMode themeMode;

  bool get isArabic => locale.languageCode == 'ar';

  AppSettings copyWith({Locale? locale, ThemeMode? themeMode}) {
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// بيحفظ الاختيار على الجهاز (SharedPreferences). أي فشل في القراءة أو
/// الكتابة بيتتجاهل والتطبيق بيكمل بالإعدادات الافتراضية (عربي + فاتح).
class AppSettingsCubit extends Cubit<AppSettings> {
  AppSettingsCubit() : super(const AppSettings());

  static const String _localeKey = 'settings.locale';
  static const String _themeKey = 'settings.themeMode';

  static const List<Locale> supported = <Locale>[Locale('ar'), Locale('en')];

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_localeKey);
      final mode = prefs.getString(_themeKey);
      if (isClosed) return;
      emit(
        AppSettings(
          locale: code == 'en' ? const Locale('en') : const Locale('ar'),
          themeMode: switch (mode) {
            'dark' => ThemeMode.dark,
            'system' => ThemeMode.system,
            _ => ThemeMode.light,
          },
        ),
      );
    } catch (_) {
      // مفيش تخزين متاح: نفضل على الافتراضي.
    }
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode == 'en' ? 'en' : 'ar';
    emit(state.copyWith(locale: Locale(code)));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, code);
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, mode.name);
    } catch (_) {}
  }
}
