import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/firebase_mocks.dart';
import '../../helpers/navigation_helper.dart';

void main() {
  final testCrashButton = find.byKey(const Key('test_crash_button'));

  testWidgets('should show the logo and the app description', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutPage()));

    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('Ditonton merupakan'), findsOneWidget);
  });

  testWidgets('should go back when the back button is tapped', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: AboutPage.routeName,
        onGenerateRoute: (settings) => settings.name == AboutPage.routeName
            ? MaterialPageRoute(builder: (_) => const AboutPage())
            : stubRoute(settings),
      ),
    );

    await tester.tap(find.byIcon(Icons.arrow_back));
    await pumpRouteTransition(tester);

    expect(find.byType(AboutPage), findsNothing);
    expect(findRoute('/'), findsOneWidget);
  });

  group('Test Crash button', () {
    late List<ByteData?> crashCalls;

    setUp(() async {
      mockFirebase();
      await Firebase.initializeApp();
      crashCalls = mockCrashlyticsCrash();
    });

    testWidgets('should force a Crashlytics crash when tapped', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AboutPage()));

      expect(find.text('Test Crash'), findsOneWidget);
      await tester.tap(testCrashButton);
      await tester.pump();

      expect(crashCalls, hasLength(1));
    });

    testWidgets('should be hidden on platforms without Firebase', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AboutPage()));

      expect(testCrashButton, findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });
}
