import 'package:ditonton/common/exception.dart';
import 'package:ditonton/data/datasources/tv_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late TvLocalDataSourceImpl dataSource;
  late MockDatabaseHelper mockDatabaseHelper;

  setUp(() {
    mockDatabaseHelper = MockDatabaseHelper();
    dataSource = TvLocalDataSourceImpl(databaseHelper: mockDatabaseHelper);
  });

  group('save watchlist', () {
    test(
      'should return success message when insert to database is success',
      () async {
        when(mockDatabaseHelper.insertTvWatchlist(testTvTable))
            .thenAnswer((_) async => 1);
        final result = await dataSource.insertWatchlist(testTvTable);
        expect(result, 'Added to Watchlist');
      },
    );

    test(
      'should throw DatabaseException when insert to database is failed',
      () async {
        when(mockDatabaseHelper.insertTvWatchlist(testTvTable))
            .thenThrow(Exception());
        final call = dataSource.insertWatchlist(testTvTable);
        expect(() => call, throwsA(isA<DatabaseException>()));
      },
    );
  });

  group('remove watchlist', () {
    test(
      'should return success message when remove from database is success',
      () async {
        when(mockDatabaseHelper.removeTvWatchlist(testTvTable))
            .thenAnswer((_) async => 1);
        final result = await dataSource.removeWatchlist(testTvTable);
        expect(result, 'Removed from Watchlist');
      },
    );

    test(
      'should throw DatabaseException when remove from database is failed',
      () async {
        when(mockDatabaseHelper.removeTvWatchlist(testTvTable))
            .thenThrow(Exception());
        final call = dataSource.removeWatchlist(testTvTable);
        expect(() => call, throwsA(isA<DatabaseException>()));
      },
    );
  });

  group('Get TV Series By Id', () {
    test('should return TvTable when data is found', () async {
      when(mockDatabaseHelper.getTvById(1)).thenAnswer((_) async => testTvMap);
      final result = await dataSource.getTvById(1);
      expect(result, testTvTable);
    });

    test('should return null when data is not found', () async {
      when(mockDatabaseHelper.getTvById(1)).thenAnswer((_) async => null);
      final result = await dataSource.getTvById(1);
      expect(result, null);
    });
  });

  group('get watchlist TV Series', () {
    test('should return list of TvTable from database', () async {
      when(mockDatabaseHelper.getWatchlistTvs())
          .thenAnswer((_) async => [testTvMap]);
      final result = await dataSource.getWatchlistTvs();
      expect(result, [testTvTable]);
    });
  });

  group('storage errors', () {
    test(
      'getTvById should throw DatabaseException when storage fails',
      () async {
        when(mockDatabaseHelper.getTvById(1)).thenThrow(Exception('no plugin'));
        expect(
          () => dataSource.getTvById(1),
          throwsA(isA<DatabaseException>()),
        );
      },
    );

    test(
      'getWatchlistTvs should throw DatabaseException when storage fails',
      () async {
        when(mockDatabaseHelper.getWatchlistTvs())
            .thenThrow(Exception('no plugin'));
        expect(
          () => dataSource.getWatchlistTvs(),
          throwsA(isA<DatabaseException>()),
        );
      },
    );
  });
}
