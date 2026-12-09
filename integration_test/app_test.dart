import 'package:ditonton/data/datasources/db/database_helper.dart';
import 'package:ditonton/data/models/movie_table.dart';
import 'package:ditonton/data/models/tv_table.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/main.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';

import 'fake_tmdb_client.dart';

/// Integration test alur utama aplikasi dengan API TMDB palsu:
/// - Movie: home -> detail -> tambah/hapus watchlist -> watchlist -> pencarian.
/// - TV Series: drawer -> detail -> season & episode -> watchlist -> pencarian.
///
/// Jalankan di Android/emulator:
///   flutter test integration_test
/// Jalankan di Chrome (butuh chromedriver di port 4444):
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/app_test.dart -d chrome
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await di.locator.reset();
    await di.init();
    di.locator.allowReassignment = true;
    di.locator.registerLazySingleton<http.Client>(createFakeTmdbClient);

    // Pastikan watchlist bersih dari run sebelumnya.
    final databaseHelper = DatabaseHelper();
    await databaseHelper.removeWatchlist(
      const MovieTable(
        id: fakeMovieId,
        title: null,
        posterPath: null,
        overview: null,
      ),
    );
    await databaseHelper.removeTvWatchlist(
      const TvTable(id: fakeTvId, name: null, posterPath: null, overview: null),
    );
  });

  /// Gambar poster dimuat dari internet dan placeholder-nya beranimasi
  /// terus-menerus, jadi pumpAndSettle tidak bisa dipakai. Sebagai gantinya,
  /// pump sampai widget yang ditunggu muncul.
  Future<void> pumpUntilFound(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
      if (finder.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Timed out waiting for $finder');
  }

  /// Menunggu animasi transisi halaman / drawer selesai.
  Future<void> pumpTransition(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openDrawerItem(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await pumpUntilFound(tester, find.text(label));
    await pumpTransition(tester);
    await tester.tap(find.text(label));
    await pumpTransition(tester);
  }

  testWidgets('Movie: browse, detail, watchlist, and search', (tester) async {
    await tester.pumpWidget(const MyApp());
    await pumpUntilFound(tester, find.byType(MovieList));
    expect(find.byType(HomeMoviePage), findsOneWidget);
    expect(find.text('Now Playing'), findsOneWidget);

    // 1. Buka detail dari daftar "Now Playing".
    await tester.tap(
      find
          .descendant(
            of: find.byType(MovieList).first,
            matching: find.byType(InkWell),
          )
          .first,
    );
    await pumpUntilFound(tester, find.text(fakeMovieTitle));
    expect(find.byType(MovieDetailPage), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('1h 35m'), findsOneWidget);

    // 2. Tambahkan ke watchlist.
    await pumpUntilFound(tester, find.byIcon(Icons.add));
    await tester.tap(find.byKey(const Key('watchlist_button')));
    await pumpUntilFound(tester, find.text('Added to Watchlist'));
    await pumpUntilFound(tester, find.byIcon(Icons.check));

    // 3. Kembali ke home, lalu pastikan movie ada di watchlist.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await pumpTransition(tester);
    await openDrawerItem(tester, 'Watchlist Movies');
    await pumpUntilFound(tester, find.text(fakeMovieTitle));

    // 4. Hapus dari watchlist lewat halaman detail; daftar ikut kosong.
    await tester.tap(find.text(fakeMovieTitle));
    await pumpUntilFound(tester, find.byIcon(Icons.check));
    await tester.tap(find.byKey(const Key('watchlist_button')));
    await pumpUntilFound(tester, find.text('Removed from Watchlist'));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await pumpTransition(tester);
    expect(find.text('Watchlist Movies'), findsOneWidget);
    expect(find.text(fakeMovieTitle), findsNothing);

    // 5. Kembali dan cari movie lewat API.
    await tester.pageBack();
    await pumpTransition(tester);
    await tester.tap(find.byKey(const Key('search_movie_button')));
    await pumpTransition(tester);
    await tester.enterText(
      find.byKey(const Key('search_movie_field')),
      'movie',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await pumpUntilFound(tester, find.text(fakeSearchMovieTitle));
  });

  testWidgets('TV Series: browse, detail, season, watchlist, and search', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await pumpTransition(tester);

    // 1. Pindah ke halaman TV Series lewat drawer.
    await openDrawerItem(tester, 'TV Series');
    await pumpUntilFound(tester, find.byType(TvList));
    expect(find.byType(HomeTvPage), findsOneWidget);
    expect(find.text('On The Air'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Top Rated'), findsOneWidget);

    // 2. Buka detail dari daftar "On The Air".
    final firstPoster = find
        .descendant(
          of: find.byType(TvList).first,
          matching: find.byType(InkWell),
        )
        .first;
    await tester.tap(firstPoster);
    await pumpUntilFound(tester, find.text(fakeTvName));
    expect(find.byType(TvDetailPage), findsOneWidget);
    expect(find.text('Drama'), findsOneWidget);
    expect(find.text('1 Seasons'), findsOneWidget);

    // 3. Tambahkan ke watchlist (tersimpan di SQLite / localStorage).
    await pumpUntilFound(tester, find.byIcon(Icons.add));
    await tester.tap(find.byKey(const Key('watchlist_button')));
    await pumpUntilFound(tester, find.text('Added to Watchlist'));
    await pumpUntilFound(tester, find.byIcon(Icons.check));

    // 4. Buka detail season dan lihat daftar episode.
    await tester.ensureVisible(find.byType(SeasonCard));
    await tester.tap(find.byType(SeasonCard));
    await pumpUntilFound(tester, find.text('Pilot'));
    expect(find.byType(TvSeasonDetailPage), findsOneWidget);
    expect(find.text('Episode 1'), findsOneWidget);
    expect(find.text('Second Episode'), findsOneWidget);

    // 5. Kembali ke home TV, lalu buka watchlist TV.
    await tester.pageBack();
    await pumpTransition(tester);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await pumpTransition(tester);
    await openDrawerItem(tester, 'Watchlist TV Series');
    await pumpUntilFound(tester, find.text(fakeTvName));
    expect(find.text('Watchlist TV Series'), findsOneWidget);

    // 6. Kembali dan cari TV series lewat API.
    await tester.pageBack();
    await pumpTransition(tester);
    await tester.tap(find.byKey(const Key('search_tv_button')));
    await pumpTransition(tester);
    await tester.enterText(find.byKey(const Key('search_tv_field')), 'show');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await pumpUntilFound(tester, find.text(fakeSearchTvName));
  });
}
