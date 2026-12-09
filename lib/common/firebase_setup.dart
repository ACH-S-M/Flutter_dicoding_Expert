import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Firebase baru dikonfigurasi untuk Android (`android/app/google-services.json`).
/// Di web dan platform lain aplikasi tetap jalan, hanya tanpa Firebase.
bool get isFirebaseSupported =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Menyalakan Firebase lalu:
/// - mengirim setiap error yang tidak tertangani ke Crashlytics, dan
/// - mengembalikan observer Analytics untuk mencatat halaman yang dibuka.
///
/// Mengembalikan `null` kalau Firebase tidak didukung di platform ini.
Future<NavigatorObserver?> setUpFirebase() async {
  if (!isFirebaseSupported) return null;

  await Firebase.initializeApp();

  final crashlytics = FirebaseCrashlytics.instance;
  // Error dari framework Flutter (build, layout, paint).
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  // Error async yang tidak ditangkap di luar framework Flutter.
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };

  return FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance);
}
