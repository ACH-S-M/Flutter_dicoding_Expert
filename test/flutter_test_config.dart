import 'dart:async';

import 'package:ditonton/common/constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Runs once before every test file in `test/`.
///
/// `google_fonts` loads Poppins asynchronously the first time a style is used.
/// When loading finishes it fires a "system fonts changed" notification that
/// schedules a frame. If that happens inside a widget test, the frame is still
/// pending after the widget tree is disposed and the test fails with
/// "An animation is still running even after the widget tree was disposed".
///
/// Preloading the fonts here, before any test starts, removes that race.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Use only the bundled fonts in assets/google_fonts/; never hit the network.
  GoogleFonts.config.allowRuntimeFetching = false;

  // Reading the constants triggers loading every Poppins weight the app uses.
  await GoogleFonts.pendingFonts([kHeading5, kHeading6, kSubtitle, kBodyText]);

  await testMain();
}
