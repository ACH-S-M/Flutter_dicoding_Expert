import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/presentation/bloc/tv/tv_season_detail/tv_season_detail_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../dummy_data/dummy_tv_objects.dart';
import '../../../helpers/mock_usecases.dart';

void main() {
  late MockGetSeasonDetail getSeasonDetail;

  setUp(() {
    getSeasonDetail = MockGetSeasonDetail();
  });

  TvSeasonDetailBloc buildBloc() =>
      TvSeasonDetailBloc(getSeasonDetail: getSeasonDetail);

  test('initial state should be TvSeasonDetailEmpty', () {
    expect(buildBloc().state, const TvSeasonDetailEmpty());
  });

  blocTest<TvSeasonDetailBloc, TvSeasonDetailState>(
    'should emit [Loading, Loaded] when season detail is gotten successfully',
    build: () {
      when(() => getSeasonDetail.execute(1, 1))
          .thenAnswer((_) async => const Right(testSeasonDetail));
      return buildBloc();
    },
    act: (bloc) =>
        bloc.add(const FetchTvSeasonDetail(tvId: 1, seasonNumber: 1)),
    expect: () => [
      const TvSeasonDetailLoading(),
      const TvSeasonDetailLoaded(testSeasonDetail),
    ],
    verify: (_) => verify(() => getSeasonDetail.execute(1, 1)).called(1),
  );

  blocTest<TvSeasonDetailBloc, TvSeasonDetailState>(
    'should emit [Loading, Error] when getting season detail fails',
    build: () {
      when(() => getSeasonDetail.execute(1, 1))
          .thenAnswer((_) async => Left(ServerFailure('Server Failure')));
      return buildBloc();
    },
    act: (bloc) =>
        bloc.add(const FetchTvSeasonDetail(tvId: 1, seasonNumber: 1)),
    expect: () => [
      const TvSeasonDetailLoading(),
      const TvSeasonDetailError('Server Failure'),
    ],
  );

  test('events with the same values should be equal', () {
    expect(
      const FetchTvSeasonDetail(tvId: 1, seasonNumber: 2),
      const FetchTvSeasonDetail(tvId: 1, seasonNumber: 2),
    );
  });
}
