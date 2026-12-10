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
  late TVRepositoryImpl repository;
  late MockTVRemoteDataSource mockRemoteDataSource;
  late MockTVLocalDataSource mockLocalDataSource;

  setUp(() {
    mockRemoteDataSource = MockTVRemoteDataSource();
    mockLocalDataSource = MockTVLocalDataSource();
    repository = TVRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  /// Test standar untuk endpoint yang mengembalikan list TV.
  void testTVListEndpoint(
    String description, {
    required Future<dynamic> Function() remoteCall,
    required Future<Either<Failure, List<TV>>> Function() repoCall,
  }) {
    group(description, () {
      test('should return remote data when the call is successful', () async {
        when(remoteCall()).thenAnswer((_) async => testTVModelList);
        final result = await repoCall();
        verify(remoteCall());
        expect(result.getOrElse(() => []), testTVList);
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

  testTVListEndpoint(
    'On The Air TV Series',
    remoteCall: () => mockRemoteDataSource.getOnTheAirTVs(),
    repoCall: () => repository.getOnTheAirTVs(),
  );
  testTVListEndpoint(
    'Popular TV Series',
    remoteCall: () => mockRemoteDataSource.getPopularTVs(),
    repoCall: () => repository.getPopularTVs(),
  );
  testTVListEndpoint(
    'Top Rated TV Series',
    remoteCall: () => mockRemoteDataSource.getTopRatedTVs(),
    repoCall: () => repository.getTopRatedTVs(),
  );
  testTVListEndpoint(
    'TV Series Recommendations',
    remoteCall: () => mockRemoteDataSource.getTVRecommendations(1),
    repoCall: () => repository.getTVRecommendations(1),
  );
  testTVListEndpoint(
    'Search TV Series',
    remoteCall: () => mockRemoteDataSource.searchTVs('name'),
    repoCall: () => repository.searchTVs('name'),
  );

  group('Get TV Series Detail', () {
    test('should return TVDetail when the call is successful', () async {
      when(mockRemoteDataSource.getTVDetail(1))
          .thenAnswer((_) async => testTVDetailResponse);
      final result = await repository.getTVDetail(1);
      expect(result, equals(Right(testTVDetail)));
    });

    test('should return ServerFailure when the call is unsuccessful', () async {
      when(mockRemoteDataSource.getTVDetail(1)).thenThrow(ServerException());
      final result = await repository.getTVDetail(1);
      expect(result, equals(Left(ServerFailure(''))));
    });

    test('should return ConnectionFailure when there is no internet', () async {
      when(mockRemoteDataSource.getTVDetail(1))
          .thenThrow(SocketException('Failed to connect to the network'));
      final result = await repository.getTVDetail(1);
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
      when(mockLocalDataSource.insertWatchlist(testTVTable))
          .thenAnswer((_) async => 'Added to Watchlist');
      final result = await repository.saveWatchlist(testTVDetail);
      expect(result, Right('Added to Watchlist'));
    });

    test('should return DatabaseFailure when saving unsuccessful', () async {
      when(mockLocalDataSource.insertWatchlist(testTVTable))
          .thenThrow(DatabaseException('Failed to add watchlist'));
      final result = await repository.saveWatchlist(testTVDetail);
      expect(result, Left(DatabaseFailure('Failed to add watchlist')));
    });
  });

  group('remove watchlist', () {
    test('should return success message when remove successful', () async {
      when(mockLocalDataSource.removeWatchlist(testTVTable))
          .thenAnswer((_) async => 'Removed from Watchlist');
      final result = await repository.removeWatchlist(testTVDetail);
      expect(result, Right('Removed from Watchlist'));
    });

    test('should return DatabaseFailure when remove unsuccessful', () async {
      when(mockLocalDataSource.removeWatchlist(testTVTable))
          .thenThrow(DatabaseException('Failed to remove watchlist'));
      final result = await repository.removeWatchlist(testTVDetail);
      expect(result, Left(DatabaseFailure('Failed to remove watchlist')));
    });
  });

  group('get watchlist status', () {
    test('should return true when data is found', () async {
      when(mockLocalDataSource.getTVById(1))
          .thenAnswer((_) async => testTVTable);
      expect(await repository.isAddedToWatchlist(1), true);
    });

    test('should return false when data is not found', () async {
      when(mockLocalDataSource.getTVById(1)).thenAnswer((_) async => null);
      expect(await repository.isAddedToWatchlist(1), false);
    });
  });

  group('get watchlist TV Series', () {
    test('should return list of TV Series', () async {
      when(mockLocalDataSource.getWatchlistTVs())
          .thenAnswer((_) async => [testTVTable]);
      final result = await repository.getWatchlistTVs();
      expect(result.getOrElse(() => []), [testWatchlistTV]);
    });
  });

  group('storage errors', () {
    test('isAddedToWatchlist should return false when storage fails', () async {
      when(mockLocalDataSource.getTVById(1))
          .thenThrow(DatabaseException('no plugin'));
      expect(await repository.isAddedToWatchlist(1), false);
    });

    test(
      'getWatchlistTVs should return DatabaseFailure when storage fails',
      () async {
        when(mockLocalDataSource.getWatchlistTVs())
            .thenThrow(DatabaseException('no plugin'));
        final result = await repository.getWatchlistTVs();
        expect(result, Left(DatabaseFailure('no plugin')));
      },
    );
  });
}
