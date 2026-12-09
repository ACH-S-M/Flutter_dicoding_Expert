import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/usecases/get_season_detail.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'tv_season_detail_event.dart';
part 'tv_season_detail_state.dart';

class TvSeasonDetailBloc
    extends Bloc<TvSeasonDetailEvent, TvSeasonDetailState> {
  final GetSeasonDetail getSeasonDetail;

  TvSeasonDetailBloc({required this.getSeasonDetail})
    : super(const TvSeasonDetailEmpty()) {
    on<FetchTvSeasonDetail>((event, emit) async {
      emit(const TvSeasonDetailLoading());
      final result = await getSeasonDetail.execute(
        event.tvId,
        event.seasonNumber,
      );
      emit(
        result.fold(
          (failure) => TvSeasonDetailError(failure.message),
          (season) => TvSeasonDetailLoaded(season),
        ),
      );
    }, transformer: restartable());
  }
}
