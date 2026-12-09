import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/domain/usecases/get_movie_detail.dart';
import 'package:ditonton/domain/usecases/get_movie_recommendations.dart';
import 'package:ditonton/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton/domain/usecases/remove_watchlist.dart';
import 'package:ditonton/domain/usecases/save_watchlist.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'movie_detail_event.dart';
part 'movie_detail_state.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetMovieDetail getMovieDetail;
  final GetMovieRecommendations getMovieRecommendations;
  final GetWatchListStatus getWatchListStatus;
  final SaveWatchlist saveWatchlist;
  final RemoveWatchlist removeWatchlist;

  MovieDetailBloc({
    required this.getMovieDetail,
    required this.getMovieRecommendations,
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const MovieDetailState()) {
    // restartable: kalau pengguna pindah ke movie lain (rekomendasi) sebelum
    // data movie sebelumnya selesai dimuat, hasil lama diabaikan.
    on<FetchMovieDetail>(_onFetchMovieDetail, transformer: restartable());
    on<LoadMovieWatchlistStatus>(_onLoadWatchlistStatus);
    on<AddMovieToWatchlist>(_onAddToWatchlist);
    on<RemoveMovieFromWatchlist>(_onRemoveFromWatchlist);
  }

  Future<void> _onFetchMovieDetail(
    FetchMovieDetail event,
    Emitter<MovieDetailState> emit,
  ) async {
    emit(state.copyWith(movieState: RequestState.loading));

    final detailResult = await getMovieDetail.execute(event.id);
    final recommendationResult = await getMovieRecommendations.execute(
      event.id,
    );

    detailResult.fold(
      (failure) => emit(
        state.copyWith(
          movieState: RequestState.error,
          message: failure.message,
        ),
      ),
      (movie) => emit(
        recommendationResult.fold(
          (failure) => state.copyWith(
            movieState: RequestState.loaded,
            movie: movie,
            recommendationState: RequestState.error,
            message: failure.message,
          ),
          (movies) => state.copyWith(
            movieState: RequestState.loaded,
            movie: movie,
            recommendationState: RequestState.loaded,
            recommendations: movies,
          ),
        ),
      ),
    );
  }

  Future<void> _onLoadWatchlistStatus(
    LoadMovieWatchlistStatus event,
    Emitter<MovieDetailState> emit,
  ) async {
    final isAdded = await getWatchListStatus.execute(event.id);
    emit(state.copyWith(isAddedToWatchlist: isAdded));
  }

  Future<void> _onAddToWatchlist(
    AddMovieToWatchlist event,
    Emitter<MovieDetailState> emit,
  ) async {
    _clearWatchlistMessage(emit);
    final result = await saveWatchlist.execute(event.movie);
    final message = result.fold((failure) => failure.message, (msg) => msg);
    final isAdded = await getWatchListStatus.execute(event.movie.id);
    emit(
      state.copyWith(watchlistMessage: message, isAddedToWatchlist: isAdded),
    );
  }

  Future<void> _onRemoveFromWatchlist(
    RemoveMovieFromWatchlist event,
    Emitter<MovieDetailState> emit,
  ) async {
    _clearWatchlistMessage(emit);
    final result = await removeWatchlist.execute(event.movie);
    final message = result.fold((failure) => failure.message, (msg) => msg);
    final isAdded = await getWatchListStatus.execute(event.movie.id);
    emit(
      state.copyWith(watchlistMessage: message, isAddedToWatchlist: isAdded),
    );
  }

  /// Kosongkan pesan watchlist sebelumnya agar pesan yang sama tetap
  /// memicu BlocListener ketika muncul lagi.
  void _clearWatchlistMessage(Emitter<MovieDetailState> emit) {
    if (state.watchlistMessage.isNotEmpty) {
      emit(state.copyWith(watchlistMessage: ''));
    }
  }
}
