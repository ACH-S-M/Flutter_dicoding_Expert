import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/usecases/get_season_detail.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'tv_season_detail_event.dart';
part 'tv_season_detail_state.dart';

class TVSeasonDetailBloc
    extends Bloc<TVSeasonDetailEvent, TVSeasonDetailState> {
  final GetSeasonDetail getSeasonDetail;

  TVSeasonDetailBloc({required this.getSeasonDetail})
    : super(const TVSeasonDetailEmpty()) {
    on<FetchTVSeasonDetail>((event, emit) async {
      emit(const TVSeasonDetailLoading());
      final result = await getSeasonDetail.execute(
        event.tvId,
        event.seasonNumber,
      );
      emit(
        result.fold(
          (failure) => TVSeasonDetailError(failure.message),
          (season) => TVSeasonDetailLoaded(season),
        ),
      );
    }, transformer: restartable());
  }
}
