import 'dart:async';
import 'dart:convert';

import 'package:ditonton/data/models/movie_table.dart';
import 'package:ditonton/data/models/tv_table.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static DatabaseHelper? _databaseHelper;
  DatabaseHelper._instance() {
    _databaseHelper = this;
  }

  factory DatabaseHelper() => _databaseHelper ?? DatabaseHelper._instance();

  /// sqflite tidak berjalan di browser. Di web, watchlist disimpan lewat
  /// shared_preferences (localStorage) supaya tetap persisten setelah browser
  /// ditutup. Di Android/iOS tetap memakai SQLite.
  @visibleForTesting
  static bool useKeyValueStorage = kIsWeb;

  static Database? _database;

  /// Tutup koneksi SQLite agar test berikutnya membuka database baru.
  @visibleForTesting
  static Future<void> closeDatabase() async {
    await _database?.close();
    _database = null;
  }

  Future<Database?> get database async {
    _database ??= await _initDb();
    return _database;
  }

  static const String _tblWatchlist = 'watchlist';
  static const String _tblWatchlistTv = 'watchlist_tv';

  Future<Database> _initDb() async {
    final path = await getDatabasesPath();
    final databasePath = '$path/ditonton.db';

    return openDatabase(
      databasePath,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE  $_tblWatchlist (
        id INTEGER PRIMARY KEY,
        title TEXT,
        overview TEXT,
        posterPath TEXT
      );
    ''');
    await _createTvTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createTvTable(db);
    }
  }

  Future<void> _createTvTable(Database db) async {
    await db.execute('''
      CREATE TABLE  $_tblWatchlistTv (
        id INTEGER PRIMARY KEY,
        name TEXT,
        overview TEXT,
        posterPath TEXT
      );
    ''');
  }

  // ---------------------------------------------------------------- Movie

  Future<int> insertWatchlist(MovieTable movie) =>
      _insert(_tblWatchlist, movie.id, movie.toJson());

  Future<int> removeWatchlist(MovieTable movie) =>
      _delete(_tblWatchlist, movie.id);

  Future<Map<String, dynamic>?> getMovieById(int id) =>
      _getById(_tblWatchlist, id);

  Future<List<Map<String, dynamic>>> getWatchlistMovies() =>
      _getAll(_tblWatchlist);

  // ------------------------------------------------------------- TV Series

  Future<int> insertTvWatchlist(TvTable tv) =>
      _insert(_tblWatchlistTv, tv.id, tv.toJson());

  Future<int> removeTvWatchlist(TvTable tv) => _delete(_tblWatchlistTv, tv.id);

  Future<Map<String, dynamic>?> getTvById(int id) =>
      _getById(_tblWatchlistTv, id);

  Future<List<Map<String, dynamic>>> getWatchlistTvs() =>
      _getAll(_tblWatchlistTv);

  // --------------------------------------------------------------- helpers

  Future<int> _insert(String table, int id, Map<String, dynamic> row) async {
    if (useKeyValueStorage) {
      final rows = await _readKeyValue(table);
      rows[id] = row;
      await _writeKeyValue(table, rows);
      return id;
    }
    final db = await database;
    return await db!.insert(table, row);
  }

  Future<int> _delete(String table, int id) async {
    if (useKeyValueStorage) {
      final rows = await _readKeyValue(table);
      final removed = rows.remove(id);
      await _writeKeyValue(table, rows);
      return removed == null ? 0 : 1;
    }
    final db = await database;
    return await db!.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> _getById(String table, int id) async {
    if (useKeyValueStorage) {
      final rows = await _readKeyValue(table);
      return rows[id];
    }
    final db = await database;
    final results = await db!.query(table, where: 'id = ?', whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> _getAll(String table) async {
    if (useKeyValueStorage) {
      final rows = await _readKeyValue(table);
      return rows.values.toList();
    }
    final db = await database;
    return await db!.query(table);
  }

  static String _storageKey(String table) => 'ditonton_$table';

  Future<Map<int, Map<String, dynamic>>> _readKeyValue(String table) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey(table));
    if (raw == null) return {};
    final list = jsonDecode(raw) as List<dynamic>;
    return {
      for (final item in list)
        (item['id'] as int): Map<String, dynamic>.from(item as Map),
    };
  }

  Future<void> _writeKeyValue(
    String table,
    Map<int, Map<String, dynamic>> rows,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey(table), jsonEncode(rows.values.toList()));
  }
}
