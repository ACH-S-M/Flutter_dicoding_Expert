part of 'tv_detail_bloc.dart';

class TvDetailState extends Equatable {
  final RequestState tvState;
  final TvDetail? tv;
  final RequestState recommendationState;
  final List<Tv> recommendations;
  final String message;
  final bool isAddedToWatchlist;

  /// Pesan hasil tambah / hapus watchlist. Dikosongkan setiap kali aksi
  /// watchlist dimulai, sehingga UI bisa menampilkan pesan yang sama lagi.
  final String watchlistMessage;

  const TvDetailState({
    this.tvState = RequestState.Empty,
    this.tv,
    this.recommendationState = RequestState.Empty,
    this.recommendations = const [],
    this.message = '',
    this.isAddedToWatchlist = false,
    this.watchlistMessage = '',
  });

  TvDetailState copyWith({
    RequestState? tvState,
    TvDetail? tv,
    RequestState? recommendationState,
    List<Tv>? recommendations,
    String? message,
    bool? isAddedToWatchlist,
    String? watchlistMessage,
  }) {
    return TvDetailState(
      tvState: tvState ?? this.tvState,
      tv: tv ?? this.tv,
      recommendationState: recommendationState ?? this.recommendationState,
      recommendations: recommendations ?? this.recommendations,
      message: message ?? this.message,
      isAddedToWatchlist: isAddedToWatchlist ?? this.isAddedToWatchlist,
      watchlistMessage: watchlistMessage ?? this.watchlistMessage,
    );
  }

  @override
  List<Object?> get props => [
        tvState,
        tv,
        recommendationState,
        recommendations,
        message,
        isAddedToWatchlist,
        watchlistMessage,
      ];
}
