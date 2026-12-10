import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../dummy_data/dummy_tv_objects.dart';
import '../../../helpers/mock_usecases.dart';
import '../list/list_bloc_test_cases.dart';

void main() {
  late MockGetOnTheAirTVs getOnTheAirTVs;
  late MockGetPopularTVs getPopularTVs;
  late MockGetTopRatedTVs getTopRatedTVs;
  late MockGetWatchlistTVs getWatchlistTVs;
  late MockSearchTVs searchTVs;

  setUp(() {
    getOnTheAirTVs = MockGetOnTheAirTVs();
    getPopularTVs = MockGetPopularTVs();
    getTopRatedTVs = MockGetTopRatedTVs();
    getWatchlistTVs = MockGetWatchlistTVs();
    searchTVs = MockSearchTVs();
  });

  fetchListBlocTests<TV>(
    name: 'OnTheAirTVsBloc',
    build: () => OnTheAirTVsBloc(getOnTheAirTVs),
    stub: (result) =>
        when(() => getOnTheAirTVs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getOnTheAirTVs.execute()).called(1),
    items: testTVList,
  );

  fetchListBlocTests<TV>(
    name: 'PopularTVsBloc',
    build: () => PopularTVsBloc(getPopularTVs),
    stub: (result) =>
        when(() => getPopularTVs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getPopularTVs.execute()).called(1),
    items: testTVList,
  );

  fetchListBlocTests<TV>(
    name: 'TopRatedTVsBloc',
    build: () => TopRatedTVsBloc(getTopRatedTVs),
    stub: (result) =>
        when(() => getTopRatedTVs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getTopRatedTVs.execute()).called(1),
    items: testTVList,
  );

  fetchListBlocTests<TV>(
    name: 'WatchlistTVsBloc',
    build: () => WatchlistTVsBloc(getWatchlistTVs),
    stub: (result) =>
        when(() => getWatchlistTVs.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getWatchlistTVs.execute()).called(1),
    items: [testWatchlistTV],
  );

  searchListBlocTests<TV>(
    name: 'SearchTVsBloc',
    build: () => SearchTVsBloc(searchTVs),
    stub: (query, result, {delay = Duration.zero}) =>
        when(() => searchTVs.execute(query)).thenAnswer((_) async {
          await Future.delayed(delay);
          return result;
        }),
    verifyCalled: (query) => verify(() => searchTVs.execute(query)).called(1),
    items: testTVList,
  );
}
