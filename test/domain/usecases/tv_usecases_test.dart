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
  late MockTvRepository mockTvRepository;

  setUp(() {
    mockTvRepository = MockTvRepository();
  });

  final tTvs = <Tv>[];

  test(
    'GetOnTheAirTvs should get list of TV Series from the repository',
    () async {
      when(mockTvRepository.getOnTheAirTvs())
          .thenAnswer((_) async => Right(tTvs));
      final result = await GetOnTheAirTvs(mockTvRepository).execute();
      expect(result, Right(tTvs));
    },
  );

  test(
    'GetPopularTvs should get list of TV Series from the repository',
    () async {
      when(mockTvRepository.getPopularTvs())
          .thenAnswer((_) async => Right(tTvs));
      final result = await GetPopularTvs(mockTvRepository).execute();
      expect(result, Right(tTvs));
    },
  );

  test(
    'GetTopRatedTvs should get list of TV Series from the repository',
    () async {
      when(mockTvRepository.getTopRatedTvs())
          .thenAnswer((_) async => Right(tTvs));
      final result = await GetTopRatedTvs(mockTvRepository).execute();
      expect(result, Right(tTvs));
    },
  );

  test('GetTvDetail should get TV Series detail from the repository', () async {
    when(mockTvRepository.getTvDetail(1))
        .thenAnswer((_) async => Right(testTvDetail));
    final result = await GetTvDetail(mockTvRepository).execute(1);
    expect(result, Right(testTvDetail));
  });

  test(
    'GetTvRecommendations should get list of TV Series from the repository',
    () async {
      when(mockTvRepository.getTvRecommendations(1))
          .thenAnswer((_) async => Right(tTvs));
      final result = await GetTvRecommendations(mockTvRepository).execute(1);
      expect(result, Right(tTvs));
    },
  );

  test(
    'GetSeasonDetail should get season detail from the repository',
    () async {
      when(mockTvRepository.getSeasonDetail(1, 1))
          .thenAnswer((_) async => Right(testSeasonDetail));
      final result = await GetSeasonDetail(mockTvRepository).execute(1, 1);
      expect(result, Right(testSeasonDetail));
    },
  );

  test('SearchTvs should get list of TV Series from the repository', () async {
    when(mockTvRepository.searchTvs('name'))
        .thenAnswer((_) async => Right(testTvList));
    final result = await SearchTvs(mockTvRepository).execute('name');
    expect(result, Right(testTvList));
  });

  test(
    'GetTvWatchlistStatus should get watchlist status from the repository',
    () async {
      when(mockTvRepository.isAddedToWatchlist(1))
          .thenAnswer((_) async => true);
      final result = await GetTvWatchlistStatus(mockTvRepository).execute(1);
      expect(result, true);
    },
  );

  test('SaveTvWatchlist should save TV Series to the repository', () async {
    when(mockTvRepository.saveWatchlist(testTvDetail))
        .thenAnswer((_) async => Right('Added to Watchlist'));
    final result = await SaveTvWatchlist(mockTvRepository)
        .execute(testTvDetail);
    verify(mockTvRepository.saveWatchlist(testTvDetail));
    expect(result, Right('Added to Watchlist'));
  });

  test(
    'RemoveTvWatchlist should remove TV Series from the repository',
    () async {
      when(mockTvRepository.removeWatchlist(testTvDetail))
          .thenAnswer((_) async => Right('Removed from Watchlist'));
      final result = await RemoveTvWatchlist(mockTvRepository)
          .execute(testTvDetail);
      verify(mockTvRepository.removeWatchlist(testTvDetail));
      expect(result, Right('Removed from Watchlist'));
    },
  );

  test(
    'GetWatchlistTvs should get list of TV Series from the repository',
    () async {
      when(mockTvRepository.getWatchlistTvs())
          .thenAnswer((_) async => Right(testTvList));
      final result = await GetWatchlistTvs(mockTvRepository).execute();
      expect(result, Right(testTvList));
    },
  );
}
