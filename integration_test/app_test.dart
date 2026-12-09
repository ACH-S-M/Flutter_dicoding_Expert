import 'package:ditonton/data/datasources/db/database_helper.dart';
import 'package:ditonton/data/models/tv_table.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/main.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';

import 'fake_tmdb_client.dart';

/// Integration test alur utama fitur TV Series:
/// Home Movie -> drawer -> TV Series -> detail -> season & episode ->
/// tambah watchlist -> halaman watchlist -> pencarian.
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
    di.init();
    di.locator.allowReassignment = true;
    di.locator.registerLazySingleton<http.Client>(createFakeTmdbClient);

    // Pastikan watchlist bersih dari run sebelumnya.
    await DatabaseHelper().removeTvWatchlist(const TvTable(
        id: fakeTvId, name: null, posterPath: null, overview: null));
  });

  /// Gambar poster dimuat dari internet dan placeholder-nya beranimasi
  /// terus-menerus, jadi pumpAndSettle tidak bisa dipakai. Sebagai gantinya,
  /// pump sampai widget yang ditunggu muncul.
  Future<void> pumpUntilFound(WidgetTester tester, Finder finder,
      {Duration timeout = const Duration(seconds: 15)}) async {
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

  testWidgets('TV Series: browse, detail, season, watchlist, and search',
      (tester) async {
    await tester.pumpWidget(MyApp());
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
            of: find.byType(TvList).first, matching: find.byType(InkWell))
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
