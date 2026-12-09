import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/usecases/get_on_the_air_tvs.dart';
import 'package:ditonton/domain/usecases/get_popular_tvs.dart';
import 'package:ditonton/domain/usecases/get_top_rated_tvs.dart';
import 'package:ditonton/domain/usecases/get_watchlist_tvs.dart';
import 'package:ditonton/presentation/provider/on_the_air_tvs_notifier.dart';
import 'package:ditonton/presentation/provider/popular_tvs_notifier.dart';
import 'package:ditonton/presentation/provider/top_rated_tvs_notifier.dart';
import 'package:ditonton/presentation/provider/watchlist_tv_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import 'tv_category_notifiers_test.mocks.dart';

@GenerateMocks([GetOnTheAirTvs, GetPopularTvs, GetTopRatedTvs, GetWatchlistTvs])
void main() {
  late MockGetOnTheAirTvs mockGetOnTheAirTvs;
  late MockGetPopularTvs mockGetPopularTvs;
  late MockGetTopRatedTvs mockGetTopRatedTvs;
  late MockGetWatchlistTvs mockGetWatchlistTvs;

  setUp(() {
    mockGetOnTheAirTvs = MockGetOnTheAirTvs();
    mockGetPopularTvs = MockGetPopularTvs();
    mockGetTopRatedTvs = MockGetTopRatedTvs();
    mockGetWatchlistTvs = MockGetWatchlistTvs();
  });

  group('OnTheAirTvsNotifier', () {
    test('should change state to loading then loaded with data', () async {
      when(mockGetOnTheAirTvs.execute())
          .thenAnswer((_) async => Right(testTvList));
      final notifier = OnTheAirTvsNotifier(mockGetOnTheAirTvs);
      var calls = 0;
      notifier.addListener(() => calls++);
      final future = notifier.fetchOnTheAirTvs();
      expect(notifier.state, RequestState.Loading);
      await future;
      expect(notifier.state, RequestState.Loaded);
      expect(notifier.tvs, testTvList);
      expect(calls, 2);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetOnTheAirTvs.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      final notifier = OnTheAirTvsNotifier(mockGetOnTheAirTvs);
      await notifier.fetchOnTheAirTvs();
      expect(notifier.state, RequestState.Error);
      expect(notifier.message, 'Server Failure');
    });
  });

  group('PopularTvsNotifier', () {
    test('should change tvs data when data is gotten successfully', () async {
      when(mockGetPopularTvs.execute())
          .thenAnswer((_) async => Right(testTvList));
      final notifier = PopularTvsNotifier(mockGetPopularTvs);
      await notifier.fetchPopularTvs();
      expect(notifier.state, RequestState.Loaded);
      expect(notifier.tvs, testTvList);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetPopularTvs.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      final notifier = PopularTvsNotifier(mockGetPopularTvs);
      await notifier.fetchPopularTvs();
      expect(notifier.state, RequestState.Error);
      expect(notifier.message, 'Server Failure');
    });
  });

  group('TopRatedTvsNotifier', () {
    test('should change tvs data when data is gotten successfully', () async {
      when(mockGetTopRatedTvs.execute())
          .thenAnswer((_) async => Right(testTvList));
      final notifier = TopRatedTvsNotifier(mockGetTopRatedTvs);
      await notifier.fetchTopRatedTvs();
      expect(notifier.state, RequestState.Loaded);
      expect(notifier.tvs, testTvList);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetTopRatedTvs.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      final notifier = TopRatedTvsNotifier(mockGetTopRatedTvs);
      await notifier.fetchTopRatedTvs();
      expect(notifier.state, RequestState.Error);
      expect(notifier.message, 'Server Failure');
    });
  });

  group('WatchlistTvNotifier', () {
    test('should change tvs data when data is gotten successfully', () async {
      when(mockGetWatchlistTvs.execute())
          .thenAnswer((_) async => Right([testWatchlistTv]));
      final notifier = WatchlistTvNotifier(mockGetWatchlistTvs);
      await notifier.fetchWatchlistTvs();
      expect(notifier.state, RequestState.Loaded);
      expect(notifier.tvs, [testWatchlistTv]);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetWatchlistTvs.execute())
          .thenAnswer((_) async => Left(DatabaseFailure("Can't get data")));
      final notifier = WatchlistTvNotifier(mockGetWatchlistTvs);
      await notifier.fetchWatchlistTvs();
      expect(notifier.state, RequestState.Error);
      expect(notifier.message, "Can't get data");
    });
  });
}
