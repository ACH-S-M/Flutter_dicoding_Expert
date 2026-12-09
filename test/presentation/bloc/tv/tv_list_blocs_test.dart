import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../dummy_data/dummy_tv_objects.dart';
import '../../../helpers/mock_usecases.dart';
import '../list/list_bloc_test_cases.dart';

void main() {
  late MockGetOnTheAirTvs getOnTheAirTvs;
  late MockGetPopularTvs getPopularTvs;
  late MockGetTopRatedTvs getTopRatedTvs;
  late MockGetWatchlistTvs getWatchlistTvs;
  late MockSearchTvs searchTvs;

  setUp(() {
    getOnTheAirTvs = MockGetOnTheAirTvs();
    getPopularTvs = MockGetPopularTvs();
    getTopRatedTvs = MockGetTopRatedTvs();
    getWatchlistTvs = MockGetWatchlistTvs();
    searchTvs = MockSearchTvs();
  });

  fetchListBlocTests<Tv>(
    name: 'OnTheAirTvsBloc',
    build: () => OnTheAirTvsBloc(getOnTheAirTvs),
    stub: (result) =>
        when(() => getOnTheAirTvs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getOnTheAirTvs.execute()).called(1),
    items: testTvList,
  );

  fetchListBlocTests<Tv>(
    name: 'PopularTvsBloc',
    build: () => PopularTvsBloc(getPopularTvs),
    stub: (result) =>
        when(() => getPopularTvs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getPopularTvs.execute()).called(1),
    items: testTvList,
  );

  fetchListBlocTests<Tv>(
    name: 'TopRatedTvsBloc',
    build: () => TopRatedTvsBloc(getTopRatedTvs),
    stub: (result) =>
        when(() => getTopRatedTvs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getTopRatedTvs.execute()).called(1),
    items: testTvList,
  );

  fetchListBlocTests<Tv>(
    name: 'WatchlistTvsBloc',
    build: () => WatchlistTvsBloc(getWatchlistTvs),
    stub: (result) =>
        when(() => getWatchlistTvs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getWatchlistTvs.execute()).called(1),
    items: [testWatchlistTv],
  );

  searchListBlocTests<Tv>(
    name: 'SearchTvsBloc',
    build: () => SearchTvsBloc(searchTvs),
    stub: (query, result, {delay = Duration.zero}) =>
        when(() => searchTvs.execute(query)).thenAnswer((_) async {
          await Future.delayed(delay);
          return result;
        }),
    verifyCalled: (query) => verify(() => searchTvs.execute(query)).called(1),
    items: testTvList,
  );
}
