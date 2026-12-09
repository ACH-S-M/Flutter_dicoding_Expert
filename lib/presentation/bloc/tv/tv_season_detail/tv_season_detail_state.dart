part of 'tv_season_detail_bloc.dart';

sealed class TvSeasonDetailState extends Equatable {
  const TvSeasonDetailState();

  @override
  List<Object?> get props => [];
}

final class TvSeasonDetailEmpty extends TvSeasonDetailState {
  const TvSeasonDetailEmpty();
}

final class TvSeasonDetailLoading extends TvSeasonDetailState {
  const TvSeasonDetailLoading();
}

final class TvSeasonDetailLoaded extends TvSeasonDetailState {
  final SeasonDetail season;

  const TvSeasonDetailLoaded(this.season);

  @override
  List<Object?> get props => [season];
}

final class TvSeasonDetailError extends TvSeasonDetailState {
  final String message;

  const TvSeasonDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
