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
  late MockGetTVDetail getTVDetail;
  late MockGetTVRecommendations getTVRecommendations;
  late MockGetTVWatchlistStatus getWatchListStatus;
  late MockSaveTVWatchlist saveWatchlist;
  late MockRemoveTVWatchlist removeWatchlist;

  const tId = 1;

  setUp(() {
    getTVDetail = MockGetTVDetail();
    getTVRecommendations = MockGetTVRecommendations();
    getWatchListStatus = MockGetTVWatchlistStatus();
    saveWatchlist = MockSaveTVWatchlist();
    removeWatchlist = MockRemoveTVWatchlist();
  });

  TVDetailBloc buildBloc() => TVDetailBloc(
    getTVDetail: getTVDetail,
    getTVRecommendations: getTVRecommendations,
    getWatchListStatus: getWatchListStatus,
    saveWatchlist: saveWatchlist,
    removeWatchlist: removeWatchlist,
  );

  test('initial state should be empty', () {
    expect(buildBloc().state, const TVDetailState());
    expect(buildBloc().state.tvState, RequestState.empty);
  });

  group('FetchTVDetail', () {
    blocTest<TVDetailBloc, TVDetailState>(
      'should emit [Loading, Loaded] with detail and recommendations',
      build: () {
        when(() => getTVDetail.execute(tId))
            .thenAnswer((_) async => Right(testTVDetail));
        when(() => getTVRecommendations.execute(tId))
            .thenAnswer((_) async => const Right(testTVList));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchTVDetail(tId)),
      expect: () => [
        const TVDetailState(tvState: RequestState.loading),
        TVDetailState(
          tvState: RequestState.loaded,
          tv: testTVDetail,
          recommendationState: RequestState.loaded,
          recommendations: testTVList,
        ),
      ],
      verify: (_) {
        verify(() => getTVDetail.execute(tId)).called(1);
        verify(() => getTVRecommendations.execute(tId)).called(1);
      },
    );

    blocTest<TVDetailBloc, TVDetailState>(
      'should emit [Loading, Error] when getting detail fails',
      build: () {
        when(() => getTVDetail.execute(tId))
            .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
        when(() => getTVRecommendations.execute(tId))
            .thenAnswer((_) async => const Right(testTVList));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchTVDetail(tId)),
      expect: () => [
        const TVDetailState(tvState: RequestState.loading),
        const TVDetailState(
          tvState: RequestState.error,
          message: 'Server Failure',
        ),
      ],
    );

    blocTest<TVDetailBloc, TVDetailState>(
      'should emit recommendation Error when getting recommendations fails',
      build: () {
        when(() => getTVDetail.execute(tId))
            .thenAnswer((_) async => Right(testTVDetail));
        when(() => getTVRecommendations.execute(tId))
            .thenAnswer((_) async => Left(ConnectionFailure('No connection')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchTVDetail(tId)),
      expect: () => [
        const TVDetailState(tvState: RequestState.loading),
        TVDetailState(
          tvState: RequestState.loaded,
          tv: testTVDetail,
          recommendationState: RequestState.error,
          message: 'No connection',
        ),
      ],
    );

    blocTest<TVDetailBloc, TVDetailState>(
      'should only keep the result of the latest request',
      build: () {
        when(() => getTVDetail.execute(tId)).thenAnswer((_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return Left(ServerFailure('stale'));
        });
        when(() => getTVDetail.execute(2))
            .thenAnswer((_) async => Right(testTVDetail));
        when(() => getTVRecommendations.execute(any()))
            .thenAnswer((_) async => const Right(testTVList));
        return buildBloc();
      },
      act: (bloc) => bloc
        ..add(const FetchTVDetail(tId))
        ..add(const FetchTVDetail(2)),
      wait: const Duration(milliseconds: 200),
      expect: () => [
        const TVDetailState(tvState: RequestState.loading),
        TVDetailState(
          tvState: RequestState.loaded,
          tv: testTVDetail,
          recommendationState: RequestState.loaded,
          recommendations: testTVList,
        ),
      ],
    );
  });

  group('Watchlist', () {
    blocTest<TVDetailBloc, TVDetailState>(
      'should update watchlist status when LoadTVWatchlistStatus is added',
      build: () {
        when(() => getWatchListStatus.execute(tId))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LoadTVWatchlistStatus(tId)),
      expect: () => [const TVDetailState(isAddedToWatchlist: true)],
    );

    blocTest<TVDetailBloc, TVDetailState>(
      'should save to watchlist, then emit success message and new status',
      build: () {
        when(() => saveWatchlist.execute(testTVDetail))
            .thenAnswer((_) async => const Right('Added to Watchlist'));
        when(() => getWatchListStatus.execute(testTVDetail.id))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(AddTVToWatchlist(testTVDetail)),
      expect: () => [
        const TVDetailState(
          isAddedToWatchlist: true,
          watchlistMessage: TVDetailBloc.watchlistAddSuccessMessage,
        ),
      ],
      verify: (_) {
        verify(() => saveWatchlist.execute(testTVDetail)).called(1);
        verify(() => getWatchListStatus.execute(testTVDetail.id)).called(1);
      },
    );

    blocTest<TVDetailBloc, TVDetailState>(
      'should emit the same failure message again on a repeated failure',
      seed: () => const TVDetailState(watchlistMessage: 'Failed'),
      build: () {
        when(() => saveWatchlist.execute(testTVDetail))
            .thenAnswer((_) async => Left(DatabaseFailure('Failed')));
        when(() => getWatchListStatus.execute(testTVDetail.id))
            .thenAnswer((_) async => false);
        return buildBloc();
      },
      act: (bloc) => bloc.add(AddTVToWatchlist(testTVDetail)),
      expect: () => [
        const TVDetailState(),
        const TVDetailState(watchlistMessage: 'Failed'),
      ],
    );

    blocTest<TVDetailBloc, TVDetailState>(
      'should remove from watchlist and emit success message',
      seed: () => const TVDetailState(isAddedToWatchlist: true),
      build: () {
        when(() => removeWatchlist.execute(testTVDetail))
            .thenAnswer((_) async => const Right('Removed from Watchlist'));
        when(() => getWatchListStatus.execute(testTVDetail.id))
            .thenAnswer((_) async => false);
        return buildBloc();
      },
      act: (bloc) => bloc.add(RemoveTVFromWatchlist(testTVDetail)),
      expect: () => [
        const TVDetailState(
          watchlistMessage: TVDetailBloc.watchlistRemoveSuccessMessage,
        ),
      ],
      verify: (_) {
        verify(() => removeWatchlist.execute(testTVDetail)).called(1);
      },
    );

    blocTest<TVDetailBloc, TVDetailState>(
      'should emit failure message when removing from watchlist fails',
      seed: () => const TVDetailState(isAddedToWatchlist: true),
      build: () {
        when(() => removeWatchlist.execute(testTVDetail))
            .thenAnswer((_) async => Left(DatabaseFailure('Failed')));
        when(() => getWatchListStatus.execute(testTVDetail.id))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(RemoveTVFromWatchlist(testTVDetail)),
      expect: () => [
        const TVDetailState(
          isAddedToWatchlist: true,
          watchlistMessage: 'Failed',
        ),
      ],
    );
  });
}
