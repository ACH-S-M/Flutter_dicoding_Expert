part of 'tv_detail_bloc.dart';

sealed class TvDetailEvent extends Equatable {
  const TvDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Muat detail tv series beserta rekomendasinya.
final class FetchTvDetail extends TvDetailEvent {
  final int id;

  const FetchTvDetail(this.id);

  @override
  List<Object?> get props => [id];
}

final class LoadTvWatchlistStatus extends TvDetailEvent {
  final int id;

  const LoadTvWatchlistStatus(this.id);

  @override
  List<Object?> get props => [id];
}

final class AddTvToWatchlist extends TvDetailEvent {
  final TvDetail tv;

  const AddTvToWatchlist(this.tv);

  @override
  List<Object?> get props => [tv];
}

final class RemoveTvFromWatchlist extends TvDetailEvent {
  final TvDetail tv;

  const RemoveTvFromWatchlist(this.tv);

  @override
  List<Object?> get props => [tv];
}
