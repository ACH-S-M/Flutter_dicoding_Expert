import 'dart:io';

import 'package:ditonton/data/datasources/db/database_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../dummy_data/dummy_tv_objects.dart';

/// Menguji mode SQLite (Android/iOS) memakai sqflite_common_ffi, sehingga
/// database sungguhan bisa dibuat di mesin lokal maupun CI.
void main() {
  late Directory tempDir;
  late DatabaseHelper databaseHelper;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ditonton_db_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    DatabaseHelper.useKeyValueStorage = false;
    databaseHelper = DatabaseHelper();
  });

  tearDown(() async {
    await DatabaseHelper.closeDatabase();
    await tempDir.delete(recursive: true);
  });

  test('should create both watchlist tables on a fresh install', () async {
    final db = await databaseHelper.database;
    final tables = await db!.query(
      'sqlite_master',
      columns: ['name'],
      where: 'type = ?',
      whereArgs: ['table'],
    );

    expect(
      tables.map((row) => row['name']),
      containsAll(['watchlist', 'watchlist_tv']),
    );
  });

  test('should insert, read, list, and remove a movie', () async {
    expect(await databaseHelper.getMovieById(1), isNull);

    await databaseHelper.insertWatchlist(testMovieTable);
    expect(await databaseHelper.getMovieById(1), testMovieTable.toJson());
    expect(await databaseHelper.getWatchlistMovies(), [
      testMovieTable.toJson(),
    ]);

    expect(await databaseHelper.removeWatchlist(testMovieTable), 1);
    expect(await databaseHelper.getWatchlistMovies(), isEmpty);
  });

  test('should insert, read, list, and remove a tv series', () async {
    expect(await databaseHelper.getTvById(1), isNull);

    await databaseHelper.insertTvWatchlist(testTvTable);
    expect(await databaseHelper.getTvById(1), testTvTable.toJson());
    expect(await databaseHelper.getWatchlistTvs(), [testTvTable.toJson()]);

    expect(await databaseHelper.removeTvWatchlist(testTvTable), 1);
    expect(await databaseHelper.getTvById(1), isNull);
  });

  test('should add the tv table when upgrading from version 1', () async {
    // Database versi 1 (sebelum fitur TV series) hanya punya tabel movie.
    final oldDb = await databaseFactory.openDatabase(
      '${tempDir.path}/ditonton.db',
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => db.execute(
          'CREATE TABLE watchlist (id INTEGER PRIMARY KEY, title TEXT, '
          'overview TEXT, posterPath TEXT)',
        ),
      ),
    );
    await oldDb.insert('watchlist', testMovieTable.toJson());
    await oldDb.close();

    await databaseHelper.insertTvWatchlist(testTvTable);

    expect(await databaseHelper.getWatchlistTvs(), [testTvTable.toJson()]);
    // Data movie lama tetap ada setelah upgrade.
    expect(await databaseHelper.getWatchlistMovies(), [
      testMovieTable.toJson(),
    ]);
  });
}
