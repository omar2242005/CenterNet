import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../../core/theme/app_palette.dart';
import '../../l10n/app_localizations.dart';

/// مقاس الرمز بالـ dp. لازم يفضل = مقاس صورة النيتيف (768px عند xxxhdpi
/// = 192dp) عشان الانتقال من النيتيف لهنا ما يبانش.
const double kSplashLogoSize = 192;

/// الصورة نفسها اللي النيتيف بيعرضها (flutter_native_splash.yaml).
const String kSplashLogoAsset = 'assets/images/splash_symbol.png';

/// شاشة بداية جوه التطبيق بعد الـ native splash.
///
/// أول فريم هنا مطابق للنيتيف بالظبط (نفس اللون ونفس الرمز بنفس المقاس في
/// نص الشاشة)، بعد كده:
/// 1. الرمز ثابت لحظة قصيرة واسم التطبيق بيظهر تحته.
/// 2. الرمز بيكبر لحد ما يملا الشاشة وبيتلاشى، وبعدين [onDone].
///
/// اللون بيتبع مظهر الجهاز (زي النيتيف) مش إعداد التطبيق، لأن إعداد التطبيق
/// لسه ما اتحمّلش وقت البداية. الحركة بتشتغل حتى لو الجهاز قافل الأنيميشن.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onDone,
    this.hold = const Duration(milliseconds: 500),
    this.zoom = const Duration(milliseconds: 600),
  });

  /// بتتنادى مرة واحدة لما الحركة تخلص.
  final VoidCallback onDone;

  /// المرحلة الأولى: الرمز ثابت والاسم بيظهر.
  final Duration hold;

  /// المرحلة التانية: الرمز بيكبر ويتلاشى.
  final Duration zoom;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// أقصى تكبير للرمز: كفاية يغطي أي شاشة (الرمز نفسه 192dp).
  static const double _maxScale = 10;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.hold + widget.zoom,
    // الحركة دي هوية التطبيق: تشتغل حتى لو الجهاز قافل الأنيميشن
    // (Animation scale = off) أو توفير بطارية أو إزالة الأنيميشن.
    animationBehavior: AnimationBehavior.preserve,
  );

  late final double _split =
      widget.hold.inMicroseconds / (widget.hold + widget.zoom).inMicroseconds;

  // الاسم: يظهر في أول جزء من الثبات، وبعدين يختفي بسرعة أول ما التكبير يبدأ.
  late final Animation<double> _nameOpacity = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: _split * 0.6,
    ),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: _split * 0.4),
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 0.0),
      weight: (1 - _split) * 0.3,
    ),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: (1 - _split) * 0.7),
  ]).animate(_controller);

  // الرمز: ثابت 1.0 في فترة الثبات، وبعدين يكبر بتسارع.
  late final Animation<double> _logoScale =
      Tween<double>(begin: 1, end: _maxScale).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(_split, 1.0, curve: Curves.easeInCubic),
        ),
      );

  // الرمز بيتلاشى في آخر 40% من التكبير، والخلفية بتفضل بنفس اللون.
  late final Animation<double> _logoOpacity = Tween<double>(begin: 1, end: 0)
      .animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(_split + (1 - _split) * 0.6, 1.0),
        ),
      );

  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) widget.onDone();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  /// بنفك الصورة قبل ما نشيل النيتيف (لو مثبّت)، فأول فريم Flutter يبان فيه
  /// الرمز على طول من غير وميض، وبعدين الحركة تبدأ.
  Future<void> _start() async {
    try {
      await precacheImage(const AssetImage(kSplashLogoAsset), context);
    } catch (_) {
      // الصورة مش هتمنع التطبيق يفتح.
    }
    FlutterNativeSplash.remove();
    if (mounted) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final palette = dark ? AppPalette.dark : AppPalette.light;

    return Scaffold(
      backgroundColor: palette.background,
      body: Center(
        // الرمز هو اللي في النص بالظبط. الاسم بره الصندوق عشان ما يزحزحش الرمز.
        child: SizedBox(
          width: kSplashLogoSize,
          height: kSplashLogoSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              FadeTransition(
                opacity: _logoOpacity,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: Image.asset(
                    kSplashLogoAsset,
                    width: kSplashLogoSize,
                    height: kSplashLogoSize,
                    semanticLabel: l10n.appName,
                  ),
                ),
              ),
              Positioned(
                top: kSplashLogoSize,
                left: -60,
                right: -60,
                child: FadeTransition(
                  opacity: _nameOpacity,
                  child: Text(
                    l10n.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
