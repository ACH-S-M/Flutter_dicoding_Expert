import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:ditonton/common/exception.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/data/repositories/tv_repository_impl.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late TvRepositoryImpl repository;
  late MockTvRemoteDataSource mockRemoteDataSource;
  late MockTvLocalDataSource mockLocalDataSource;

  setUp(() {
    mockRemoteDataSource = MockTvRemoteDataSource();
    mockLocalDataSource = MockTvLocalDataSource();
    repository = TvRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  /// Test standar untuk endpoint yang mengembalikan list TV.
  void testTvListEndpoint(
    String description, {
    required Future<dynamic> Function() remoteCall,
    required Future<Either<Failure, List<Tv>>> Function() repoCall,
  }) {
    group(description, () {
      test('should return remote data when the call is successful', () async {
        when(remoteCall()).thenAnswer((_) async => testTvModelList);
        final result = await repoCall();
        verify(remoteCall());
        expect(result.getOrElse(() => []), testTvList);
      });

      test(
        'should return ServerFailure when the call is unsuccessful',
        () async {
          when(remoteCall()).thenThrow(ServerException());
          final result = await repoCall();
          expect(result, equals(Left(ServerFailure(''))));
        },
      );

      test(
        'should return ConnectionFailure when there is no internet',
        () async {
          when(remoteCall())
              .thenThrow(SocketException('Failed to connect to the network'));
          final result = await repoCall();
          expect(
            result,
            equals(Left(ConnectionFailure('Failed to connect to the network'))),
          );
        },
      );

      test(
        'should return SslFailure when the certificate is rejected',
        () async {
          when(remoteCall())
              .thenThrow(HandshakeException('CERTIFICATE_VERIFY_FAILED'));
          final result = await repoCall();
          expect(result, equals(Left(SslFailure('Certificate not valid'))));
        },
      );

      test(
        'should return ConnectionFailure on ClientException (web)',
        () async {
          when(remoteCall()).thenThrow(http.ClientException('XMLHttpRequest'));
          final result = await repoCall();
          expect(
            result,
            equals(Left(ConnectionFailure('Failed to connect to the network'))),
          );
        },
      );
    });
  }

  testTvListEndpoint(
    'On The Air TV Series',
    remoteCall: () => mockRemoteDataSource.getOnTheAirTvs(),
    repoCall: () => repository.getOnTheAirTvs(),
  );
  testTvListEndpoint(
    'Popular TV Series',
    remoteCall: () => mockRemoteDataSource.getPopularTvs(),
    repoCall: () => repository.getPopularTvs(),
  );
  testTvListEndpoint(
    'Top Rated TV Series',
    remoteCall: () => mockRemoteDataSource.getTopRatedTvs(),
    repoCall: () => repository.getTopRatedTvs(),
  );
  testTvListEndpoint(
    'TV Series Recommendations',
    remoteCall: () => mockRemoteDataSource.getTvRecommendations(1),
    repoCall: () => repository.getTvRecommendations(1),
  );
  testTvListEndpoint(
    'Search TV Series',
    remoteCall: () => mockRemoteDataSource.searchTvs('name'),
    repoCall: () => repository.searchTvs('name'),
  );

  group('Get TV Series Detail', () {
    test('should return TvDetail when the call is successful', () async {
      when(mockRemoteDataSource.getTvDetail(1))
          .thenAnswer((_) async => testTvDetailResponse);
      final result = await repository.getTvDetail(1);
      expect(result, equals(Right(testTvDetail)));
    });

    test('should return ServerFailure when the call is unsuccessful', () async {
      when(mockRemoteDataSource.getTvDetail(1)).thenThrow(ServerException());
      final result = await repository.getTvDetail(1);
      expect(result, equals(Left(ServerFailure(''))));
    });

    test('should return ConnectionFailure when there is no internet', () async {
      when(mockRemoteDataSource.getTvDetail(1))
          .thenThrow(SocketException('Failed to connect to the network'));
      final result = await repository.getTvDetail(1);
      expect(
        result,
        equals(Left(ConnectionFailure('Failed to connect to the network'))),
      );
    });
  });

  group('Get Season Detail', () {
    test('should return SeasonDetail when the call is successful', () async {
      when(mockRemoteDataSource.getSeasonDetail(1, 1))
          .thenAnswer((_) async => testSeasonDetailResponse);
      final result = await repository.getSeasonDetail(1, 1);
      expect(result, equals(Right(testSeasonDetail)));
    });

    test('should return ServerFailure when the call is unsuccessful', () async {
      when(mockRemoteDataSource.getSeasonDetail(1, 1))
          .thenThrow(ServerException());
      final result = await repository.getSeasonDetail(1, 1);
      expect(result, equals(Left(ServerFailure(''))));
    });
  });

  group('save watchlist', () {
    test('should return success message when saving successful', () async {
      when(mockLocalDataSource.insertWatchlist(testTvTable))
          .thenAnswer((_) async => 'Added to Watchlist');
      final result = await repository.saveWatchlist(testTvDetail);
      expect(result, Right('Added to Watchlist'));
    });

    test('should return DatabaseFailure when saving unsuccessful', () async {
      when(mockLocalDataSource.insertWatchlist(testTvTable))
          .thenThrow(DatabaseException('Failed to add watchlist'));
      final result = await repository.saveWatchlist(testTvDetail);
      expect(result, Left(DatabaseFailure('Failed to add watchlist')));
    });
  });

  group('remove watchlist', () {
    test('should return success message when remove successful', () async {
      when(mockLocalDataSource.removeWatchlist(testTvTable))
          .thenAnswer((_) async => 'Removed from Watchlist');
      final result = await repository.removeWatchlist(testTvDetail);
      expect(result, Right('Removed from Watchlist'));
    });

    test('should return DatabaseFailure when remove unsuccessful', () async {
      when(mockLocalDataSource.removeWatchlist(testTvTable))
          .thenThrow(DatabaseException('Failed to remove watchlist'));
      final result = await repository.removeWatchlist(testTvDetail);
      expect(result, Left(DatabaseFailure('Failed to remove watchlist')));
    });
  });

  group('get watchlist status', () {
    test('should return true when data is found', () async {
      when(mockLocalDataSource.getTvById(1))
          .thenAnswer((_) async => testTvTable);
      expect(await repository.isAddedToWatchlist(1), true);
    });

    test('should return false when data is not found', () async {
      when(mockLocalDataSource.getTvById(1)).thenAnswer((_) async => null);
      expect(await repository.isAddedToWatchlist(1), false);
    });
  });

  group('get watchlist TV Series', () {
    test('should return list of TV Series', () async {
      when(mockLocalDataSource.getWatchlistTvs())
          .thenAnswer((_) async => [testTvTable]);
      final result = await repository.getWatchlistTvs();
      expect(result.getOrElse(() => []), [testWatchlistTv]);
    });
  });

  group('storage errors', () {
    test('isAddedToWatchlist should return false when storage fails', () async {
      when(mockLocalDataSource.getTvById(1))
          .thenThrow(DatabaseException('no plugin'));
      expect(await repository.isAddedToWatchlist(1), false);
    });

    test(
      'getWatchlistTvs should return DatabaseFailure when storage fails',
      () async {
        when(mockLocalDataSource.getWatchlistTvs())
            .thenThrow(DatabaseException('no plugin'));
        final result = await repository.getWatchlistTvs();
        expect(result, Left(DatabaseFailure('no plugin')));
      },
    );
  });
}
