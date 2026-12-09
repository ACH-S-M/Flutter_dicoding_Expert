import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/usecases/get_on_the_air_tvs.dart';
import 'package:ditonton/domain/usecases/get_popular_tvs.dart';
import 'package:ditonton/domain/usecases/get_top_rated_tvs.dart';
import 'package:ditonton/presentation/provider/tv_list_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import 'tv_list_notifier_test.mocks.dart';

@GenerateMocks([GetOnTheAirTvs, GetPopularTvs, GetTopRatedTvs])
void main() {
  late TvListNotifier provider;
  late MockGetOnTheAirTvs mockGetOnTheAirTvs;
  late MockGetPopularTvs mockGetPopularTvs;
  late MockGetTopRatedTvs mockGetTopRatedTvs;
  late int listenerCallCount;

  setUp(() {
    listenerCallCount = 0;
    mockGetOnTheAirTvs = MockGetOnTheAirTvs();
    mockGetPopularTvs = MockGetPopularTvs();
    mockGetTopRatedTvs = MockGetTopRatedTvs();
    provider = TvListNotifier(
      getOnTheAirTvs: mockGetOnTheAirTvs,
      getPopularTvs: mockGetPopularTvs,
      getTopRatedTvs: mockGetTopRatedTvs,
    )..addListener(() => listenerCallCount++);
  });

  test('initial state should be Empty', () {
    expect(provider.onTheAirState, RequestState.Empty);
    expect(provider.popularTvsState, RequestState.Empty);
    expect(provider.topRatedTvsState, RequestState.Empty);
  });

  group('on the air', () {
    test('should change state to Loading when usecase is called', () {
      when(mockGetOnTheAirTvs.execute())
          .thenAnswer((_) async => Right(testTvList));
      provider.fetchOnTheAirTvs();
      expect(provider.onTheAirState, RequestState.Loading);
    });

    test('should change tvs when data is gotten successfully', () async {
      when(mockGetOnTheAirTvs.execute())
          .thenAnswer((_) async => Right(testTvList));
      await provider.fetchOnTheAirTvs();
      expect(provider.onTheAirState, RequestState.Loaded);
      expect(provider.onTheAirTvs, testTvList);
      expect(listenerCallCount, 2);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetOnTheAirTvs.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      await provider.fetchOnTheAirTvs();
      expect(provider.onTheAirState, RequestState.Error);
      expect(provider.message, 'Server Failure');
      expect(listenerCallCount, 2);
    });
  });

  group('popular', () {
    test('should change tvs when data is gotten successfully', () async {
      when(mockGetPopularTvs.execute())
          .thenAnswer((_) async => Right(testTvList));
      await provider.fetchPopularTvs();
      expect(provider.popularTvsState, RequestState.Loaded);
      expect(provider.popularTvs, testTvList);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetPopularTvs.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      await provider.fetchPopularTvs();
      expect(provider.popularTvsState, RequestState.Error);
      expect(provider.message, 'Server Failure');
    });
  });

  group('top rated', () {
    test('should change tvs when data is gotten successfully', () async {
      when(mockGetTopRatedTvs.execute())
          .thenAnswer((_) async => Right(testTvList));
      await provider.fetchTopRatedTvs();
      expect(provider.topRatedTvsState, RequestState.Loaded);
      expect(provider.topRatedTvs, testTvList);
    });

    test('should return error when data is unsuccessful', () async {
      when(mockGetTopRatedTvs.execute())
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      await provider.fetchTopRatedTvs();
      expect(provider.topRatedTvsState, RequestState.Error);
      expect(provider.message, 'Server Failure');
    });
  });
}
