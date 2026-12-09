import 'dart:async';
import 'dart:ui';

import 'package:ditonton/common/firebase_setup.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/firebase_mocks.dart';

void main() {
  late List<ByteData?> recordedErrors;

  setUp(() => recordedErrors = mockFirebase());

  test('should skip Firebase on platforms without a Firebase config', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    expect(isFirebaseSupported, isFalse);
    expect(await setUpFirebase(), isNull);
  });

  group('on Android', () {
    late FlutterExceptionHandler? originalFlutterOnError;
    late ErrorCallback? originalPlatformOnError;

    setUp(() {
      originalFlutterOnError = FlutterError.onError;
      originalPlatformOnError = PlatformDispatcher.instance.onError;
    });

    tearDown(() {
      FlutterError.onError = originalFlutterOnError;
      PlatformDispatcher.instance.onError = originalPlatformOnError;
    });

    test('should return an Analytics observer to track screens', () async {
      expect(isFirebaseSupported, isTrue);
      expect(await setUpFirebase(), isA<FirebaseAnalyticsObserver>());
    });

    test('should send uncaught errors to Crashlytics', () async {
      await setUpFirebase();

      expect(FlutterError.onError, isNot(originalFlutterOnError));
      // Di mode debug Crashlytics mencetak error ke konsol; tampung di sini
      // supaya output test tetap bersih.
      final printed = <String>[];
      final handled = runZoned(
        () => PlatformDispatcher.instance.onError!(
          Exception('boom'),
          StackTrace.current,
        ),
        zoneSpecification: ZoneSpecification(
          print: (_, _, _, line) => printed.add(line),
        ),
      );
      await pumpEventQueue();

      expect(handled, isTrue);
      expect(recordedErrors, hasLength(1));
      expect(printed, contains('Exception: boom'));
    });
  });
}
