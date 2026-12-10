import 'package:dartz/dartz.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/usecases/get_on_the_air_tvs.dart';
import 'package:ditonton/domain/usecases/get_popular_tvs.dart';
import 'package:ditonton/domain/usecases/get_season_detail.dart';
import 'package:ditonton/domain/usecases/get_top_rated_tvs.dart';
import 'package:ditonton/domain/usecases/get_tv_detail.dart';
import 'package:ditonton/domain/usecases/get_tv_recommendations.dart';
import 'package:ditonton/domain/usecases/get_tv_watchlist_status.dart';
import 'package:ditonton/domain/usecases/get_watchlist_tvs.dart';
import 'package:ditonton/domain/usecases/remove_tv_watchlist.dart';
import 'package:ditonton/domain/usecases/save_tv_watchlist.dart';
import 'package:ditonton/domain/usecases/search_tvs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockTVRepository mockTVRepository;

  setUp(() {
    mockTVRepository = MockTVRepository();
  });

  final tTVs = <TV>[];

  test(
    'GetOnTheAirTVs should get list of TV Series from the repository',
    () async {
      when(mockTVRepository.getOnTheAirTVs())
          .thenAnswer((_) async => Right(tTVs));
      final result = await GetOnTheAirTVs(mockTVRepository).execute();
      expect(result, Right(tTVs));
    },
  );

  test(
    'GetPopularTVs should get list of TV Series from the repository',
    () async {
      when(mockTVRepository.getPopularTVs())
          .thenAnswer((_) async => Right(tTVs));
      final result = await GetPopularTVs(mockTVRepository).execute();
      expect(result, Right(tTVs));
    },
  );

  test(
    'GetTopRatedTVs should get list of TV Series from the repository',
    () async {
      when(mockTVRepository.getTopRatedTVs())
          .thenAnswer((_) async => Right(tTVs));
      final result = await GetTopRatedTVs(mockTVRepository).execute();
      expect(result, Right(tTVs));
    },
  );

  test('GetTVDetail should get TV Series detail from the repository', () async {
    when(mockTVRepository.getTVDetail(1))
        .thenAnswer((_) async => Right(testTVDetail));
    final result = await GetTVDetail(mockTVRepository).execute(1);
    expect(result, Right(testTVDetail));
  });

  test(
    'GetTVRecommendations should get list of TV Series from the repository',
    () async {
      when(mockTVRepository.getTVRecommendations(1))
          .thenAnswer((_) async => Right(tTVs));
      final result = await GetTVRecommendations(mockTVRepository).execute(1);
      expect(result, Right(tTVs));
    },
  );

  test(
    'GetSeasonDetail should get season detail from the repository',
    () async {
      when(mockTVRepository.getSeasonDetail(1, 1))
          .thenAnswer((_) async => Right(testSeasonDetail));
      final result = await GetSeasonDetail(mockTVRepository).execute(1, 1);
      expect(result, Right(testSeasonDetail));
    },
  );

  test('SearchTVs should get list of TV Series from the repository', () async {
    when(mockTVRepository.searchTVs('name'))
        .thenAnswer((_) async => Right(testTVList));
    final result = await SearchTVs(mockTVRepository).execute('name');
    expect(result, Right(testTVList));
  });

  test(
    'GetTVWatchlistStatus should get watchlist status from the repository',
    () async {
      when(mockTVRepository.isAddedToWatchlist(1))
          .thenAnswer((_) async => true);
      final result = await GetTVWatchlistStatus(mockTVRepository).execute(1);
      expect(result, true);
    },
  );

  test('SaveTVWatchlist should save TV Series to the repository', () async {
    when(mockTVRepository.saveWatchlist(testTVDetail))
        .thenAnswer((_) async => Right('Added to Watchlist'));
    final result = await SaveTVWatchlist(mockTVRepository)
        .execute(testTVDetail);
    verify(mockTVRepository.saveWatchlist(testTVDetail));
    expect(result, Right('Added to Watchlist'));
  });

  test(
    'RemoveTVWatchlist should remove TV Series from the repository',
    () async {
      when(mockTVRepository.removeWatchlist(testTVDetail))
          .thenAnswer((_) async => Right('Removed from Watchlist'));
      final result = await RemoveTVWatchlist(mockTVRepository)
          .execute(testTVDetail);
      verify(mockTVRepository.removeWatchlist(testTVDetail));
      expect(result, Right('Removed from Watchlist'));
    },
  );

  test(
    'GetWatchlistTVs should get list of TV Series from the repository',
    () async {
      when(mockTVRepository.getWatchlistTVs())
          .thenAnswer((_) async => Right(testTVList));
      final result = await GetWatchlistTVs(mockTVRepository).execute();
      expect(result, Right(testTVList));
    },
  );
}
