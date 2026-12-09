import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _crashlyticsRecordErrorChannel =
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.'
    'FirebaseCrashlyticsHostApi.recordError';
const _crashlyticsCrashChannel =
    'dev.flutter.pigeon.firebase_crashlytics_platform_interface.'
    'FirebaseCrashlyticsHostApi.crash';

/// Mengganti plugin native Firebase dengan versi palsu, supaya kode yang
/// memanggil Firebase bisa dijalankan di unit/widget test.
///
/// Mengembalikan list yang bertambah setiap kali error dikirim ke Crashlytics.
List<ByteData?> mockFirebase() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestFirebaseCoreHostApi.setUp(_FakeFirebaseCore());

  final recordedErrors = <ByteData?>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler(_crashlyticsRecordErrorChannel, (message) async {
        recordedErrors.add(message);
        // Balasan pigeon untuk method `void` yang berhasil.
        return const StandardMessageCodec().encodeMessage(<Object?>[null]);
      });
  return recordedErrors;
}

/// Mencegat `FirebaseCrashlytics.instance.crash()` supaya test tidak benar-benar
/// crash. Mengembalikan list yang bertambah setiap kali `crash()` dipanggil.
List<ByteData?> mockCrashlyticsCrash() {
  final crashCalls = <ByteData?>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler(_crashlyticsCrashChannel, (message) async {
        crashCalls.add(message);
        return const StandardMessageCodec().encodeMessage(<Object?>[null]);
      });
  return crashCalls;
}

/// Sama seperti `MockFirebaseApp` bawaan firebase_core, ditambah konstanta
/// yang dikirim plugin Crashlytics native saat Firebase dinyalakan.
class _FakeFirebaseCore extends MockFirebaseApp {
  static const _pluginConstants = <String?, Object?>{
    'plugins.flutter.io/firebase_crashlytics': {
      'isCrashlyticsCollectionEnabled': true,
    },
  };

  @override
  Future<CoreInitializeResponse> initializeApp(
    String appName,
    CoreFirebaseOptions initializeAppRequest,
  ) async => _withPluginConstants(
    await super.initializeApp(appName, initializeAppRequest),
  );

  @override
  Future<List<CoreInitializeResponse>> initializeCore() async =>
      (await super.initializeCore()).map(_withPluginConstants).toList();

  CoreInitializeResponse _withPluginConstants(CoreInitializeResponse app) =>
      CoreInitializeResponse(
        name: app.name,
        options: app.options,
        pluginConstants: _pluginConstants,
      );
}
