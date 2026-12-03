import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../l10n/app_localizations.dart';
import 'splash_screen.dart';

/// بيعرض شاشة البداية المتحركة فورًا، وفي نفس الوقت بيشغّل [init]
/// (Firebase والتخزين المحلي). لما الحركة تخلص و[init] يخلص بينتقل لـ [next]
/// (اللي هي AuthGateScreen في التطبيق الحقيقي). لو [init] فشل بيعرض زرار
/// إعادة المحاولة.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.next, this.init});

  final WidgetBuilder next;

  /// شغل البداية. null = مفيش حاجة تستنّاها (الاختبارات).
  final Future<void> Function()? init;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _animationDone = false;
  bool _initDone = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _runInit();
  }

  void _retry() {
    setState(() {
      _error = null;
      _initDone = false;
    });
    _runInit();
  }

  Future<void> _runInit() async {
    try {
      await widget.init?.call();
      if (mounted) setState(() => _initDone = true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return _InitFailed(onRetry: _retry);
    if (_animationDone && _initDone) return widget.next(context);
    // نفس الـ SplashScreen طول ما إحنا مستنيين (الحركة بتفضل زي ما هي،
    // وبعد ما تخلص الرمز بيفضل ظاهر لحد ما الـ init يخلص).
    return SplashScreen(
      key: const ValueKey('splash'),
      onDone: () {
        if (mounted) setState(() => _animationDone = true);
      },
    );
  }
}

class _InitFailed extends StatelessWidget {
  const _InitFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final palette = dark ? AppPalette.dark : AppPalette.light;
    return Scaffold(
      backgroundColor: palette.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: palette.textPrimary),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
