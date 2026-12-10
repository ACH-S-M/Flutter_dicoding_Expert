import 'package:ditonton/data/datasources/db/database_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../dummy_data/dummy_tv_objects.dart';

/// Menguji mode penyimpanan key-value yang dipakai di web
/// (shared_preferences / localStorage).
void main() {
  late DatabaseHelper databaseHelper;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    DatabaseHelper.useKeyValueStorage = true;
    databaseHelper = DatabaseHelper();
  });

  group('movie watchlist (key-value storage)', () {
    test('should insert, read, list, and remove a movie', () async {
      expect(await databaseHelper.getMovieById(1), isNull);

      await databaseHelper.insertWatchlist(testMovieTable);
      expect(await databaseHelper.getMovieById(1), testMovieTable.toJson());
      expect(await databaseHelper.getWatchlistMovies(), [
        testMovieTable.toJson(),
      ]);

      expect(await databaseHelper.removeWatchlist(testMovieTable), 1);
      expect(await databaseHelper.getMovieById(1), isNull);
      expect(await databaseHelper.removeWatchlist(testMovieTable), 0);
    });
  });

  group('tv watchlist (key-value storage)', () {
    test('should insert, read, list, and remove a tv series', () async {
      expect(await databaseHelper.getTVById(1), isNull);

      await databaseHelper.insertTVWatchlist(testTVTable);
      expect(await databaseHelper.getTVById(1), testTVTable.toJson());
      expect(await databaseHelper.getWatchlistTVs(), [testTVTable.toJson()]);

      expect(await databaseHelper.removeTVWatchlist(testTVTable), 1);
      expect(await databaseHelper.getWatchlistTVs(), isEmpty);
    });

    test('should persist data between helper calls (same storage)', () async {
      await databaseHelper.insertTVWatchlist(testTVTable);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('ditonton_watchlist_tv'), isNotNull);
      // movie dan tv disimpan terpisah
      expect(await databaseHelper.getWatchlistMovies(), isEmpty);
    });
  });
}
