import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import 'app_settings.dart';

/// زرار صغير بيبدّل اللغة بين العربية والإنجليزية (لشريط شاشة الدخول).
/// بيعرض اللغة اللي هتتفعّل: "EN" لو التطبيق عربي، و"ع" لو إنجليزي.
/// لو مفيش [AppSettingsCubit] فوقه في الشجرة (زي في الاختبارات) بيختفي.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    AppSettingsCubit cubit;
    try {
      cubit = BlocProvider.of<AppSettingsCubit>(context, listen: false);
    } catch (_) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<AppSettingsCubit, AppSettings>(
      bloc: cubit,
      builder: (context, settings) {
        final toEnglish = settings.isArabic;
        return TextButton.icon(
          onPressed: () => cubit.setLocale(Locale(toEnglish ? 'en' : 'ar')),
          icon: const Icon(Icons.language, size: 20),
          label: Text(toEnglish ? 'EN' : 'ع'),
          style: TextButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ).withTooltip(l10n.settingsLanguage);
      },
    );
  }
}

extension on Widget {
  Widget withTooltip(String message) => Tooltip(message: message, child: this);
}
