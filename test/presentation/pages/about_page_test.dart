import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/navigation_helper.dart';

void main() {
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
}
