import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tvs_page.dart';
import 'package:ditonton/presentation/widgets/app_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget makeApp(String currentRoute) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('current')),
        drawer: AppDrawer(currentRoute: currentRoute),
      ),
      onGenerateRoute: (settings) => MaterialPageRoute(
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    );
  }

  Future<void> openDrawerAndTap(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('should display all menu items', (tester) async {
    await tester.pumpWidget(makeApp(HomeMoviePage.routeName));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    for (final label in [
      'Movies',
      'TV Series',
      'Watchlist Movies',
      'Watchlist TV Series',
      'About',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('should navigate to TV Series home from movie home', (
    tester,
  ) async {
    await tester.pumpWidget(makeApp(HomeMoviePage.routeName));
    await openDrawerAndTap(tester, 'TV Series');
    expect(find.text('route:${HomeTvPage.routeName}'), findsOneWidget);
  });

  testWidgets('should only close drawer when selecting the current home', (
    tester,
  ) async {
    await tester.pumpWidget(makeApp(HomeTvPage.routeName));
    await openDrawerAndTap(tester, 'TV Series');
    expect(find.text('current'), findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('should navigate to Movies home from TV home', (tester) async {
    await tester.pumpWidget(makeApp(HomeTvPage.routeName));
    await openDrawerAndTap(tester, 'Movies');
    expect(find.text('route:${HomeMoviePage.routeName}'), findsOneWidget);
  });

  for (final entry in {
    'Watchlist TV Series': WatchlistTvsPage.routeName,
    'Watchlist Movies': WatchlistMoviesPage.routeName,
    'About': AboutPage.routeName,
  }.entries) {
    testWidgets('should open ${entry.key} page', (tester) async {
      await tester.pumpWidget(makeApp(HomeTvPage.routeName));
      await openDrawerAndTap(tester, entry.key);
      expect(find.text('route:${entry.value}'), findsOneWidget);
    });
  }
}
