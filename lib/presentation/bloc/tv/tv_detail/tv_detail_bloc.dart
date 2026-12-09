import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/entities/tv_detail.dart';
import 'package:ditonton/domain/usecases/get_tv_detail.dart';
import 'package:ditonton/domain/usecases/get_tv_recommendations.dart';
import 'package:ditonton/domain/usecases/get_tv_watchlist_status.dart';
import 'package:ditonton/domain/usecases/remove_tv_watchlist.dart';
import 'package:ditonton/domain/usecases/save_tv_watchlist.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'tv_detail_event.dart';
part 'tv_detail_state.dart';

class TvDetailBloc extends Bloc<TvDetailEvent, TvDetailState> {
  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetTvDetail getTvDetail;
  final GetTvRecommendations getTvRecommendations;
  final GetTvWatchlistStatus getWatchListStatus;
  final SaveTvWatchlist saveWatchlist;
  final RemoveTvWatchlist removeWatchlist;

  TvDetailBloc({
    required this.getTvDetail,
    required this.getTvRecommendations,
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const TvDetailState()) {
    // restartable: kalau pengguna pindah ke tv series lain (rekomendasi)
    // sebelum data sebelumnya selesai dimuat, hasil lama diabaikan.
    on<FetchTvDetail>(_onFetchTvDetail, transformer: restartable());
    on<LoadTvWatchlistStatus>(_onLoadWatchlistStatus);
    on<AddTvToWatchlist>(_onAddToWatchlist);
    on<RemoveTvFromWatchlist>(_onRemoveFromWatchlist);
  }

  Future<void> _onFetchTvDetail(
    FetchTvDetail event,
    Emitter<TvDetailState> emit,
  ) async {
    emit(state.copyWith(tvState: RequestState.loading));

    final detailResult = await getTvDetail.execute(event.id);
    final recommendationResult = await getTvRecommendations.execute(event.id);

    detailResult.fold(
      (failure) => emit(
        state.copyWith(tvState: RequestState.error, message: failure.message),
      ),
      (tv) => emit(
        recommendationResult.fold(
          (failure) => state.copyWith(
            tvState: RequestState.loaded,
            tv: tv,
            recommendationState: RequestState.error,
            message: failure.message,
          ),
          (tvs) => state.copyWith(
            tvState: RequestState.loaded,
            tv: tv,
            recommendationState: RequestState.loaded,
            recommendations: tvs,
          ),
        ),
      ),
    );
  }

  Future<void> _onLoadWatchlistStatus(
    LoadTvWatchlistStatus event,
    Emitter<TvDetailState> emit,
  ) async {
    final isAdded = await getWatchListStatus.execute(event.id);
    emit(state.copyWith(isAddedToWatchlist: isAdded));
  }

  Future<void> _onAddToWatchlist(
    AddTvToWatchlist event,
    Emitter<TvDetailState> emit,
  ) async {
    _clearWatchlistMessage(emit);
    final result = await saveWatchlist.execute(event.tv);
    final message = result.fold((failure) => failure.message, (msg) => msg);
    final isAdded = await getWatchListStatus.execute(event.tv.id);
    emit(
      state.copyWith(watchlistMessage: message, isAddedToWatchlist: isAdded),
    );
  }

  Future<void> _onRemoveFromWatchlist(
    RemoveTvFromWatchlist event,
    Emitter<TvDetailState> emit,
  ) async {
    _clearWatchlistMessage(emit);
    final result = await removeWatchlist.execute(event.tv);
    final message = result.fold((failure) => failure.message, (msg) => msg);
    final isAdded = await getWatchListStatus.execute(event.tv.id);
    emit(
      state.copyWith(watchlistMessage: message, isAddedToWatchlist: isAdded),
    );
  }

  /// Kosongkan pesan watchlist sebelumnya agar pesan yang sama tetap
  /// memicu BlocListener ketika muncul lagi.
  void _clearWatchlistMessage(Emitter<TvDetailState> emit) {
    if (state.watchlistMessage.isNotEmpty) {
      emit(state.copyWith(watchlistMessage: ''));
    }
  }
}
