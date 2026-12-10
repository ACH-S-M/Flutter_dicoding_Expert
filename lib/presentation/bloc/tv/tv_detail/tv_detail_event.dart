part of 'tv_detail_bloc.dart';

sealed class TVDetailEvent extends Equatable {
  const TVDetailEvent();
}

/// Muat detail tv series beserta rekomendasinya.
final class FetchTVDetail extends TVDetailEvent {
  final int id;

  const FetchTVDetail(this.id);

  @override
  List<Object?> get props => [id];
}

final class LoadTVWatchlistStatus extends TVDetailEvent {
  final int id;

  const LoadTVWatchlistStatus(this.id);

  @override
  List<Object?> get props => [id];
}

final class AddTVToWatchlist extends TVDetailEvent {
  final TVDetail tv;

  const AddTVToWatchlist(this.tv);

  @override
  List<Object?> get props => [tv];
}

final class RemoveTVFromWatchlist extends TVDetailEvent {
  final TVDetail tv;

  const RemoveTVFromWatchlist(this.tv);

  @override
  List<Object?> get props => [tv];
}
