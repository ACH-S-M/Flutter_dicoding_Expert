import 'package:ditonton/common/exception.dart';
import 'package:ditonton/data/datasources/tv_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late TVLocalDataSourceImpl dataSource;
  late MockDatabaseHelper mockDatabaseHelper;

  setUp(() {
    mockDatabaseHelper = MockDatabaseHelper();
    dataSource = TVLocalDataSourceImpl(databaseHelper: mockDatabaseHelper);
  });

  group('save watchlist', () {
    test(
      'should return success message when insert to database is success',
      () async {
        when(mockDatabaseHelper.insertTVWatchlist(testTVTable))
            .thenAnswer((_) async => 1);
        final result = await dataSource.insertWatchlist(testTVTable);
        expect(result, 'Added to Watchlist');
      },
    );

    test(
      'should throw DatabaseException when insert to database is failed',
      () async {
        when(mockDatabaseHelper.insertTVWatchlist(testTVTable))
            .thenThrow(Exception());
        final call = dataSource.insertWatchlist(testTVTable);
        expect(() => call, throwsA(isA<DatabaseException>()));
      },
    );
  });

  group('remove watchlist', () {
    test(
      'should return success message when remove from database is success',
      () async {
        when(mockDatabaseHelper.removeTVWatchlist(testTVTable))
            .thenAnswer((_) async => 1);
        final result = await dataSource.removeWatchlist(testTVTable);
        expect(result, 'Removed from Watchlist');
      },
    );

    test(
      'should throw DatabaseException when remove from database is failed',
      () async {
        when(mockDatabaseHelper.removeTVWatchlist(testTVTable))
            .thenThrow(Exception());
        final call = dataSource.removeWatchlist(testTVTable);
        expect(() => call, throwsA(isA<DatabaseException>()));
      },
    );
  });

  group('Get TV Series By Id', () {
    test('should return TVTable when data is found', () async {
      when(mockDatabaseHelper.getTVById(1)).thenAnswer((_) async => testTVMap);
      final result = await dataSource.getTVById(1);
      expect(result, testTVTable);
    });

    test('should return null when data is not found', () async {
      when(mockDatabaseHelper.getTVById(1)).thenAnswer((_) async => null);
      final result = await dataSource.getTVById(1);
      expect(result, null);
    });
  });

  group('get watchlist TV Series', () {
    test('should return list of TVTable from database', () async {
      when(mockDatabaseHelper.getWatchlistTVs())
          .thenAnswer((_) async => [testTVMap]);
      final result = await dataSource.getWatchlistTVs();
      expect(result, [testTVTable]);
    });
  });

  group('storage errors', () {
    test(
      'getTVById should throw DatabaseException when storage fails',
      () async {
        when(mockDatabaseHelper.getTVById(1)).thenThrow(Exception('no plugin'));
        expect(
          () => dataSource.getTVById(1),
          throwsA(isA<DatabaseException>()),
        );
      },
    );

    test(
      'getWatchlistTVs should throw DatabaseException when storage fails',
      () async {
        when(mockDatabaseHelper.getWatchlistTVs())
            .thenThrow(Exception('no plugin'));
        expect(
          () => dataSource.getWatchlistTVs(),
          throwsA(isA<DatabaseException>()),
        );
      },
    );
  });
}
