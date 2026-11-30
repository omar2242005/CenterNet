import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

/// شاشة بداية جوه التطبيق: اللوجو بيظهر بتلاشي بسيط وبعدين [onDone].
/// الانتقال نفسه (لأين نروح) بيتحدد من الـ router، مش من هنا.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onDone,
    this.duration = const Duration(milliseconds: 1500),
  });

  final VoidCallback onDone;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _opacity = 1);
    });
    _timer = Timer(widget.duration, () {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      body: Center(
        child: AnimatedOpacity(
          opacity: _opacity,
          duration: const Duration(milliseconds: 600),
          child: Image.asset(
            'assets/images/splash_logo.png',
            width: 220,
            semanticLabel: 'CenterNet',
          ),
        ),
      ),
    );
  }
}