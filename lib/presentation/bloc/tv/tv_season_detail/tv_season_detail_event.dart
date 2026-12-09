part of 'tv_season_detail_bloc.dart';

sealed class TvSeasonDetailEvent extends Equatable {
  const TvSeasonDetailEvent();

  @override
  List<Object?> get props => [];
}

final class FetchTvSeasonDetail extends TvSeasonDetailEvent {
  final int tvId;
  final int seasonNumber;

  const FetchTvSeasonDetail({required this.tvId, required this.seasonNumber});

  @override
  List<Object?> get props => [tvId, seasonNumber];
}
