part of 'tv_season_detail_bloc.dart';

sealed class TVSeasonDetailState extends Equatable {
  const TVSeasonDetailState();

  @override
  List<Object?> get props => [];
}

final class TVSeasonDetailEmpty extends TVSeasonDetailState {
  const TVSeasonDetailEmpty();
}

final class TVSeasonDetailLoading extends TVSeasonDetailState {
  const TVSeasonDetailLoading();
}

final class TVSeasonDetailLoaded extends TVSeasonDetailState {
  final SeasonDetail season;

  const TVSeasonDetailLoaded(this.season);

  @override
  List<Object?> get props => [season];
}

final class TVSeasonDetailError extends TVSeasonDetailState {
  final String message;

  const TVSeasonDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
