import 'package:flutter/material.dart';

import 'splash_screen.dart';

/// بيعرض شاشة البداية المتحركة الأول، وبعدها بيعرض [next]
/// (اللي هي AuthGateScreen في التطبيق الحقيقي).
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.next});

  final WidgetBuilder next;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.next(context);
    return SplashScreen(onDone: () => setState(() => _done = true));
  }
}