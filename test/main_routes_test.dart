import 'package:ditonton/data/datasources/db/database_helper.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/main.dart' as app;
import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/on_the_air_tvs_page.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/popular_tvs_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/search_tv_page.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/pages/top_rated_tvs_page.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tvs_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/firebase_mocks.dart';

/// Menguji aplikasi utuh (`MyApp` + dependency injection asli): setiap route
/// membuka halaman yang benar. API selalu gagal dan watchlist disimpan di
/// memori, jadi test tidak butuh internet maupun SQLite.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    DatabaseHelper.useKeyValueStorage = true;
    await di.locator.reset();
    await di.init();
    di.locator.allowReassignment = true;
    di.locator.registerLazySingleton<http.Client>(
      () => MockClient((_) async => http.Response('Not Found', 404)),
    );
  });

  Future<void> openRoute(
    WidgetTester tester,
    String route, {
    Object? arguments,
  }) async {
    await tester.pumpWidget(const app.MyApp());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(route, arguments: arguments);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  group('routes', () {
    final pagesByRoute = <String, (Type, Object?)>{
      HomeMoviePage.routeName: (HomeMoviePage, null),
      PopularMoviesPage.routeName: (PopularMoviesPage, null),
      TopRatedMoviesPage.routeName: (TopRatedMoviesPage, null),
      MovieDetailPage.routeName: (MovieDetailPage, 1),
      SearchPage.routeName: (SearchPage, null),
      WatchlistMoviesPage.routeName: (WatchlistMoviesPage, null),
      HomeTVPage.routeName: (HomeTVPage, null),
      OnTheAirTVsPage.routeName: (OnTheAirTVsPage, null),
      PopularTVsPage.routeName: (PopularTVsPage, null),
      TopRatedTVsPage.routeName: (TopRatedTVsPage, null),
      TVDetailPage.routeName: (TVDetailPage, 1),
      TVSeasonDetailPage.routeName: (
        TVSeasonDetailPage,
        const TVSeasonDetailArgs(tvId: 1, seasonNumber: 1, tvName: 'Name'),
      ),
      SearchTVPage.routeName: (SearchTVPage, null),
      WatchlistTVsPage.routeName: (WatchlistTVsPage, null),
      AboutPage.routeName: (AboutPage, null),
    };

    for (final MapEntry(key: route, value: (page, arguments))
        in pagesByRoute.entries) {
      testWidgets('$route should open $page', (tester) async {
        await openRoute(tester, route, arguments: arguments);

        expect(tester.takeException(), isNull);
        expect(find.byType(page), findsOneWidget);
      });
    }

    testWidgets('unknown route should show the not found page', (tester) async {
      await openRoute(tester, '/does-not-exist');

      expect(find.text('Page not found :('), findsOneWidget);
    });
  });

  // Di web, refresh / hot restart membuka ulang route dari URL tanpa
  // arguments. Route detail harus kembali ke halaman utama, bukan crash.
  group('routes without arguments', () {
    testWidgets('TV detail without id should fall back to TV home', (
      tester,
    ) async {
      await openRoute(tester, TVDetailPage.routeName);

      expect(tester.takeException(), isNull);
      expect(find.byType(HomeTVPage), findsOneWidget);
    });

    testWidgets('TV season without args should fall back to TV home', (
      tester,
    ) async {
      await openRoute(tester, TVSeasonDetailPage.routeName);

      expect(tester.takeException(), isNull);
      expect(find.byType(HomeTVPage), findsOneWidget);
    });

    testWidgets('Movie detail without id should fall back to Movie home', (
      tester,
    ) async {
      await openRoute(tester, MovieDetailPage.routeName);

      expect(tester.takeException(), isNull);
      expect(find.byType(HomeMoviePage), findsOneWidget);
      expect(find.byType(MovieDetailPage), findsNothing);
    });
  });

  testWidgets('main should set up dependencies and show the movie home', (
    tester,
  ) async {
    mockFirebase();
    final originalFlutterOnError = FlutterError.onError;
    await di.locator.reset();

    await app.main();
    await tester.pump();

    expect(di.locator.isRegistered<http.Client>(), isTrue);
    expect(find.byType(HomeMoviePage), findsOneWidget);
    final myApp = tester.widget<app.MyApp>(find.byType(app.MyApp));
    expect(myApp.analyticsObserver, isNotNull);

    // main() memasang handler Crashlytics; kembalikan agar test lain bersih.
    FlutterError.onError = originalFlutterOnError;
  });
}
