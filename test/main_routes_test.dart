import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/main.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Di web, refresh / hot restart membuka ulang route dari URL tanpa
/// arguments. Route detail harus kembali ke halaman utama, bukan crash.
void main() {
  setUp(() async {
    await di.locator.reset();
    di.init();
    di.locator.allowReassignment = true;
    di.locator.registerLazySingleton<http.Client>(
        () => MockClient((_) async => http.Response('{"results": []}', 200)));
  });

  Future<void> pushWithoutArguments(WidgetTester tester, String route) async {
    await tester.pumpWidget(MyApp());
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(route);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('TV detail without id should fall back to TV home',
      (tester) async {
    await pushWithoutArguments(tester, TvDetailPage.ROUTE_NAME);
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeTvPage), findsOneWidget);
  });

  testWidgets('TV season without args should fall back to TV home',
      (tester) async {
    await pushWithoutArguments(tester, TvSeasonDetailPage.ROUTE_NAME);
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeTvPage), findsOneWidget);
  });

  testWidgets('Movie detail without id should fall back to Movie home',
      (tester) async {
    await pushWithoutArguments(tester, MovieDetailPage.ROUTE_NAME);
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeMoviePage), findsOneWidget);
    expect(find.byType(MovieDetailPage), findsNothing);
  });
}
