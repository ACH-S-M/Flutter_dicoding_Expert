part of 'tv_season_detail_bloc.dart';

sealed class TVSeasonDetailEvent extends Equatable {
  const TVSeasonDetailEvent();
}

final class FetchTVSeasonDetail extends TVSeasonDetailEvent {
  final int tvId;
  final int seasonNumber;

  const FetchTVSeasonDetail({required this.tvId, required this.seasonNumber});

  @override
  List<Object?> get props => [tvId, seasonNumber];
}
