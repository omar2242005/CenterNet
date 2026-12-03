import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app/app.dart';
import 'app/di.dart';
import 'app/route_guard.dart';
import 'app/router.dart';
import 'features/auth/screens/auth_gate_screen.dart';
import 'features/splash/splash_gate.dart';
import 'core/services/local_store.dart';
import 'firebase_options.dart';

bool _ready = false;

/// التهيئة التقيلة (Firebase والتخزين المحلي). بتتشغّل جوه [SplashGate]
/// بالتوازي مع حركة البداية، عشان التطبيق يرسم أول فريم فورًا.
Future<void> _bootstrap() async {
  if (_ready) return;
  // إعادة المحاولة بعد فشل في النص: نبدأ التسجيل من الأول.
  await sl.reset();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  // لازم قبل أي استخدام تاني لـ Firestore
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  // للتجربة على الـ Emulator بدل Firebase الحقيقي:
  //   flutter run --dart-define=USE_EMULATOR=true
  // (10.0.2.2 = جهاز الكمبيوتر من جوه محاكي أندرويد. لجهاز حقيقي ابعت
  //  --dart-define=EMULATOR_HOST=<IP الكمبيوتر>)
  if (const bool.fromEnvironment('USE_EMULATOR')) {
    const host = String.fromEnvironment(
      'EMULATOR_HOST',
      defaultValue: '10.0.2.2',
    );
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  }
  tz.initializeTimeZones();
  configureDependencies(await LocalStore.open());
  _ready = true;
}

Future<void> main() async {
  // النيتيف يفضل ظاهر لحد ما شاشة Flutter تجهز (SplashScreen بتشيله).
  FlutterNativeSplash.preserve(
    widgetsBinding: WidgetsFlutterBinding.ensureInitialized(),
  );
  runApp(
    CenterNetApp(
      router: buildRouter(
        splashBuilder: (_) =>
            SplashGate(init: _bootstrap, next: (_) => const AuthGateScreen()),
        // قبل ما التهيئة تخلص مفيش Repositories، فمفيش حراسة (شاشة البداية بس).
        redirect: (context, state) =>
            _ready ? appRedirect(context, state) : null,
      ),
    ),
  );
}
