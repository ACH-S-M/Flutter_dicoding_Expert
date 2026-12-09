import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../dummy_data/dummy_tv_objects.dart';
import '../../../helpers/mock_usecases.dart';

void main() {
  late MockGetTvDetail getTvDetail;
  late MockGetTvRecommendations getTvRecommendations;
  late MockGetTvWatchlistStatus getWatchListStatus;
  late MockSaveTvWatchlist saveWatchlist;
  late MockRemoveTvWatchlist removeWatchlist;

  const tId = 1;

  setUp(() {
    getTvDetail = MockGetTvDetail();
    getTvRecommendations = MockGetTvRecommendations();
    getWatchListStatus = MockGetTvWatchlistStatus();
    saveWatchlist = MockSaveTvWatchlist();
    removeWatchlist = MockRemoveTvWatchlist();
  });

  TvDetailBloc buildBloc() => TvDetailBloc(
        getTvDetail: getTvDetail,
        getTvRecommendations: getTvRecommendations,
        getWatchListStatus: getWatchListStatus,
        saveWatchlist: saveWatchlist,
        removeWatchlist: removeWatchlist,
      );

  test('initial state should be empty', () {
    expect(buildBloc().state, const TvDetailState());
    expect(buildBloc().state.tvState, RequestState.Empty);
  });

  group('FetchTvDetail', () {
    blocTest<TvDetailBloc, TvDetailState>(
      'should emit [Loading, Loaded] with detail and recommendations',
      build: () {
        when(() => getTvDetail.execute(tId))
            .thenAnswer((_) async => Right(testTvDetail));
        when(() => getTvRecommendations.execute(tId))
            .thenAnswer((_) async => const Right(testTvList));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchTvDetail(tId)),
      expect: () => [
        const TvDetailState(tvState: RequestState.Loading),
        TvDetailState(
          tvState: RequestState.Loaded,
          tv: testTvDetail,
          recommendationState: RequestState.Loaded,
          recommendations: testTvList,
        ),
      ],
      verify: (_) {
        verify(() => getTvDetail.execute(tId)).called(1);
        verify(() => getTvRecommendations.execute(tId)).called(1);
      },
    );

    blocTest<TvDetailBloc, TvDetailState>(
      'should emit [Loading, Error] when getting detail fails',
      build: () {
        when(() => getTvDetail.execute(tId))
            .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
        when(() => getTvRecommendations.execute(tId))
            .thenAnswer((_) async => const Right(testTvList));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchTvDetail(tId)),
      expect: () => [
        const TvDetailState(tvState: RequestState.Loading),
        const TvDetailState(
          tvState: RequestState.Error,
          message: 'Server Failure',
        ),
      ],
    );

    blocTest<TvDetailBloc, TvDetailState>(
      'should emit recommendation Error when getting recommendations fails',
      build: () {
        when(() => getTvDetail.execute(tId))
            .thenAnswer((_) async => Right(testTvDetail));
        when(() => getTvRecommendations.execute(tId))
            .thenAnswer((_) async => Left(ConnectionFailure('No connection')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchTvDetail(tId)),
      expect: () => [
        const TvDetailState(tvState: RequestState.Loading),
        TvDetailState(
          tvState: RequestState.Loaded,
          tv: testTvDetail,
          recommendationState: RequestState.Error,
          message: 'No connection',
        ),
      ],
    );

    blocTest<TvDetailBloc, TvDetailState>(
      'should only keep the result of the latest request',
      build: () {
        when(() => getTvDetail.execute(tId)).thenAnswer((_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return Left(ServerFailure('stale'));
        });
        when(() => getTvDetail.execute(2))
            .thenAnswer((_) async => Right(testTvDetail));
        when(() => getTvRecommendations.execute(any()))
            .thenAnswer((_) async => const Right(testTvList));
        return buildBloc();
      },
      act: (bloc) => bloc
        ..add(const FetchTvDetail(tId))
        ..add(const FetchTvDetail(2)),
      wait: const Duration(milliseconds: 200),
      expect: () => [
        const TvDetailState(tvState: RequestState.Loading),
        TvDetailState(
          tvState: RequestState.Loaded,
          tv: testTvDetail,
          recommendationState: RequestState.Loaded,
          recommendations: testTvList,
        ),
      ],
    );
  });

  group('Watchlist', () {
    blocTest<TvDetailBloc, TvDetailState>(
      'should update watchlist status when LoadTvWatchlistStatus is added',
      build: () {
        when(() => getWatchListStatus.execute(tId))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LoadTvWatchlistStatus(tId)),
      expect: () => [const TvDetailState(isAddedToWatchlist: true)],
    );

    blocTest<TvDetailBloc, TvDetailState>(
      'should save to watchlist, then emit success message and new status',
      build: () {
        when(() => saveWatchlist.execute(testTvDetail))
            .thenAnswer((_) async => const Right('Added to Watchlist'));
        when(() => getWatchListStatus.execute(testTvDetail.id))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(AddTvToWatchlist(testTvDetail)),
      expect: () => [
        const TvDetailState(
          isAddedToWatchlist: true,
          watchlistMessage: TvDetailBloc.watchlistAddSuccessMessage,
        ),
      ],
      verify: (_) {
        verify(() => saveWatchlist.execute(testTvDetail)).called(1);
        verify(() => getWatchListStatus.execute(testTvDetail.id)).called(1);
      },
    );

    blocTest<TvDetailBloc, TvDetailState>(
      'should emit the same failure message again on a repeated failure',
      seed: () => const TvDetailState(watchlistMessage: 'Failed'),
      build: () {
        when(() => saveWatchlist.execute(testTvDetail))
            .thenAnswer((_) async => Left(DatabaseFailure('Failed')));
        when(() => getWatchListStatus.execute(testTvDetail.id))
            .thenAnswer((_) async => false);
        return buildBloc();
      },
      act: (bloc) => bloc.add(AddTvToWatchlist(testTvDetail)),
      expect: () => [
        const TvDetailState(),
        const TvDetailState(watchlistMessage: 'Failed'),
      ],
    );

    blocTest<TvDetailBloc, TvDetailState>(
      'should remove from watchlist and emit success message',
      seed: () => const TvDetailState(isAddedToWatchlist: true),
      build: () {
        when(() => removeWatchlist.execute(testTvDetail))
            .thenAnswer((_) async => const Right('Removed from Watchlist'));
        when(() => getWatchListStatus.execute(testTvDetail.id))
            .thenAnswer((_) async => false);
        return buildBloc();
      },
      act: (bloc) => bloc.add(RemoveTvFromWatchlist(testTvDetail)),
      expect: () => [
        const TvDetailState(
          watchlistMessage: TvDetailBloc.watchlistRemoveSuccessMessage,
        ),
      ],
      verify: (_) {
        verify(() => removeWatchlist.execute(testTvDetail)).called(1);
      },
    );

    blocTest<TvDetailBloc, TvDetailState>(
      'should emit failure message when removing from watchlist fails',
      seed: () => const TvDetailState(isAddedToWatchlist: true),
      build: () {
        when(() => removeWatchlist.execute(testTvDetail))
            .thenAnswer((_) async => Left(DatabaseFailure('Failed')));
        when(() => getWatchListStatus.execute(testTvDetail.id))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(RemoveTvFromWatchlist(testTvDetail)),
      expect: () => [
        const TvDetailState(
          isAddedToWatchlist: true,
          watchlistMessage: 'Failed',
        ),
      ],
    );
  });
}
