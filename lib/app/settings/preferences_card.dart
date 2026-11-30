import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import 'app_settings.dart';

/// كارت اللغة والمظهر. حطه في أي شاشة (حسابي، تسجيل الدخول).
/// لو مفيش [AppSettingsCubit] فوقه في الشجرة (زي في الاختبارات) بيختفي.
class PreferencesCard extends StatelessWidget {
  const PreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    AppSettingsCubit cubit;
    try {
      cubit = BlocProvider.of<AppSettingsCubit>(context, listen: false);
    } catch (_) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocBuilder<AppSettingsCubit, AppSettings>(
      bloc: cubit,
      builder: (context, settings) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.settingsLanguage, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const <ButtonSegment<String>>[
                      ButtonSegment<String>(value: 'ar', label: Text('العربية')),
                      ButtonSegment<String>(value: 'en', label: Text('English')),
                    ],
                    selected: <String>{settings.locale.languageCode},
                    onSelectionChanged: (s) => cubit.setLocale(Locale(s.first)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.settingsTheme, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: <ButtonSegment<ThemeMode>>[
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        label: Text(l10n.themeLight),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        label: Text(l10n.themeDark),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        label: Text(l10n.themeSystem),
                      ),
                    ],
                    selected: <ThemeMode>{settings.themeMode},
                    onSelectionChanged: (s) => cubit.setThemeMode(s.first),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}