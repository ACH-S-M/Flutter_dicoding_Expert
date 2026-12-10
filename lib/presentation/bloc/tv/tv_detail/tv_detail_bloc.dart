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

class TVDetailBloc extends Bloc<TVDetailEvent, TVDetailState> {
  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetTVDetail getTVDetail;
  final GetTVRecommendations getTVRecommendations;
  final GetTVWatchlistStatus getWatchListStatus;
  final SaveTVWatchlist saveWatchlist;
  final RemoveTVWatchlist removeWatchlist;

  TVDetailBloc({
    required this.getTVDetail,
    required this.getTVRecommendations,
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const TVDetailState()) {
    // restartable: kalau pengguna pindah ke tv series lain (rekomendasi)
    // sebelum data sebelumnya selesai dimuat, hasil lama diabaikan.
    on<FetchTVDetail>(_onFetchTVDetail, transformer: restartable());
    on<LoadTVWatchlistStatus>(_onLoadWatchlistStatus);
    on<AddTVToWatchlist>(_onAddToWatchlist);
    on<RemoveTVFromWatchlist>(_onRemoveFromWatchlist);
  }

  Future<void> _onFetchTVDetail(
    FetchTVDetail event,
    Emitter<TVDetailState> emit,
  ) async {
    emit(state.copyWith(tvState: RequestState.loading));

    final detailResult = await getTVDetail.execute(event.id);
    final recommendationResult = await getTVRecommendations.execute(event.id);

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
    LoadTVWatchlistStatus event,
    Emitter<TVDetailState> emit,
  ) async {
    final isAdded = await getWatchListStatus.execute(event.id);
    emit(state.copyWith(isAddedToWatchlist: isAdded));
  }

  Future<void> _onAddToWatchlist(
    AddTVToWatchlist event,
    Emitter<TVDetailState> emit,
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
    RemoveTVFromWatchlist event,
    Emitter<TVDetailState> emit,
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
  void _clearWatchlistMessage(Emitter<TVDetailState> emit) {
    if (state.watchlistMessage.isNotEmpty) {
      emit(state.copyWith(watchlistMessage: ''));
    }
  }
}
