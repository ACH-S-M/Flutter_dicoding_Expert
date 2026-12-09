import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../dummy_data/dummy_objects.dart';
import '../../../helpers/mock_usecases.dart';

void main() {
  late MockGetMovieDetail getMovieDetail;
  late MockGetMovieRecommendations getMovieRecommendations;
  late MockGetWatchListStatus getWatchListStatus;
  late MockSaveWatchlist saveWatchlist;
  late MockRemoveWatchlist removeWatchlist;

  const tId = 1;

  setUp(() {
    getMovieDetail = MockGetMovieDetail();
    getMovieRecommendations = MockGetMovieRecommendations();
    getWatchListStatus = MockGetWatchListStatus();
    saveWatchlist = MockSaveWatchlist();
    removeWatchlist = MockRemoveWatchlist();
  });

  MovieDetailBloc buildBloc() => MovieDetailBloc(
        getMovieDetail: getMovieDetail,
        getMovieRecommendations: getMovieRecommendations,
        getWatchListStatus: getWatchListStatus,
        saveWatchlist: saveWatchlist,
        removeWatchlist: removeWatchlist,
      );

  test('initial state should be empty', () {
    expect(buildBloc().state, const MovieDetailState());
    expect(buildBloc().state.movieState, RequestState.Empty);
  });

  group('FetchMovieDetail', () {
    blocTest<MovieDetailBloc, MovieDetailState>(
      'should emit [Loading, Loaded] with detail and recommendations',
      build: () {
        when(() => getMovieDetail.execute(tId))
            .thenAnswer((_) async => Right(testMovieDetail));
        when(() => getMovieRecommendations.execute(tId))
            .thenAnswer((_) async => Right(testMovieList));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchMovieDetail(tId)),
      expect: () => [
        const MovieDetailState(movieState: RequestState.Loading),
        MovieDetailState(
          movieState: RequestState.Loaded,
          movie: testMovieDetail,
          recommendationState: RequestState.Loaded,
          recommendations: testMovieList,
        ),
      ],
      verify: (_) {
        verify(() => getMovieDetail.execute(tId)).called(1);
        verify(() => getMovieRecommendations.execute(tId)).called(1);
      },
    );

    blocTest<MovieDetailBloc, MovieDetailState>(
      'should emit [Loading, Error] when getting detail fails',
      build: () {
        when(() => getMovieDetail.execute(tId))
            .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
        when(() => getMovieRecommendations.execute(tId))
            .thenAnswer((_) async => Right(testMovieList));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchMovieDetail(tId)),
      expect: () => [
        const MovieDetailState(movieState: RequestState.Loading),
        const MovieDetailState(
          movieState: RequestState.Error,
          message: 'Server Failure',
        ),
      ],
    );

    blocTest<MovieDetailBloc, MovieDetailState>(
      'should emit recommendation Error when getting recommendations fails',
      build: () {
        when(() => getMovieDetail.execute(tId))
            .thenAnswer((_) async => Right(testMovieDetail));
        when(() => getMovieRecommendations.execute(tId))
            .thenAnswer((_) async => Left(ServerFailure('Failed')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const FetchMovieDetail(tId)),
      expect: () => [
        const MovieDetailState(movieState: RequestState.Loading),
        MovieDetailState(
          movieState: RequestState.Loaded,
          movie: testMovieDetail,
          recommendationState: RequestState.Error,
          message: 'Failed',
        ),
      ],
    );
  });

  group('Watchlist', () {
    blocTest<MovieDetailBloc, MovieDetailState>(
      'should update watchlist status when LoadMovieWatchlistStatus is added',
      build: () {
        when(() => getWatchListStatus.execute(tId))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LoadMovieWatchlistStatus(tId)),
      expect: () => [const MovieDetailState(isAddedToWatchlist: true)],
    );

    blocTest<MovieDetailBloc, MovieDetailState>(
      'should save to watchlist, then emit success message and new status',
      build: () {
        when(() => saveWatchlist.execute(testMovieDetail))
            .thenAnswer((_) async => Right('Added to Watchlist'));
        when(() => getWatchListStatus.execute(testMovieDetail.id))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(AddMovieToWatchlist(testMovieDetail)),
      expect: () => [
        const MovieDetailState(
          isAddedToWatchlist: true,
          watchlistMessage: MovieDetailBloc.watchlistAddSuccessMessage,
        ),
      ],
      verify: (_) {
        verify(() => saveWatchlist.execute(testMovieDetail)).called(1);
        verify(() => getWatchListStatus.execute(testMovieDetail.id)).called(1);
      },
    );

    blocTest<MovieDetailBloc, MovieDetailState>(
      'should emit failure message when saving to watchlist fails',
      build: () {
        when(() => saveWatchlist.execute(testMovieDetail))
            .thenAnswer((_) async => Left(DatabaseFailure('Failed')));
        when(() => getWatchListStatus.execute(testMovieDetail.id))
            .thenAnswer((_) async => false);
        return buildBloc();
      },
      act: (bloc) => bloc.add(AddMovieToWatchlist(testMovieDetail)),
      expect: () => [const MovieDetailState(watchlistMessage: 'Failed')],
    );

    blocTest<MovieDetailBloc, MovieDetailState>(
      'should remove from watchlist, clearing the previous message first',
      seed: () => const MovieDetailState(
        isAddedToWatchlist: true,
        watchlistMessage: MovieDetailBloc.watchlistAddSuccessMessage,
      ),
      build: () {
        when(() => removeWatchlist.execute(testMovieDetail))
            .thenAnswer((_) async => Right('Removed from Watchlist'));
        when(() => getWatchListStatus.execute(testMovieDetail.id))
            .thenAnswer((_) async => false);
        return buildBloc();
      },
      act: (bloc) => bloc.add(RemoveMovieFromWatchlist(testMovieDetail)),
      expect: () => [
        const MovieDetailState(isAddedToWatchlist: true),
        const MovieDetailState(
          watchlistMessage: MovieDetailBloc.watchlistRemoveSuccessMessage,
        ),
      ],
      verify: (_) {
        verify(() => removeWatchlist.execute(testMovieDetail)).called(1);
      },
    );

    blocTest<MovieDetailBloc, MovieDetailState>(
      'should emit failure message when removing from watchlist fails',
      seed: () => const MovieDetailState(isAddedToWatchlist: true),
      build: () {
        when(() => removeWatchlist.execute(testMovieDetail))
            .thenAnswer((_) async => Left(DatabaseFailure('Failed')));
        when(() => getWatchListStatus.execute(testMovieDetail.id))
            .thenAnswer((_) async => true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(RemoveMovieFromWatchlist(testMovieDetail)),
      expect: () => [
        const MovieDetailState(
          isAddedToWatchlist: true,
          watchlistMessage: 'Failed',
        ),
      ],
    );
  });
}
