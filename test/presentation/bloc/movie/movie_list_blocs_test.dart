import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../dummy_data/dummy_objects.dart';
import '../../../helpers/mock_usecases.dart';
import '../list/list_bloc_test_cases.dart';

void main() {
  late MockGetNowPlayingMovies getNowPlayingMovies;
  late MockGetPopularMovies getPopularMovies;
  late MockGetTopRatedMovies getTopRatedMovies;
  late MockGetWatchlistMovies getWatchlistMovies;
  late MockSearchMovies searchMovies;

  setUp(() {
    getNowPlayingMovies = MockGetNowPlayingMovies();
    getPopularMovies = MockGetPopularMovies();
    getTopRatedMovies = MockGetTopRatedMovies();
    getWatchlistMovies = MockGetWatchlistMovies();
    searchMovies = MockSearchMovies();
  });

  fetchListBlocTests<Movie>(
    name: 'NowPlayingMoviesBloc',
    build: () => NowPlayingMoviesBloc(getNowPlayingMovies),
    stub: (result) =>
        when(() => getNowPlayingMovies.execute())
            .thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getNowPlayingMovies.execute()).called(1),
    items: testMovieList,
  );

  fetchListBlocTests<Movie>(
    name: 'PopularMoviesBloc',
    build: () => PopularMoviesBloc(getPopularMovies),
    stub: (result) =>
        when(() => getPopularMovies.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getPopularMovies.execute()).called(1),
    items: testMovieList,
  );

  fetchListBlocTests<Movie>(
    name: 'TopRatedMoviesBloc',
    build: () => TopRatedMoviesBloc(getTopRatedMovies),
    stub: (result) =>
        when(() => getTopRatedMovies.execute()).thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getTopRatedMovies.execute()).called(1),
    items: testMovieList,
  );

  fetchListBlocTests<Movie>(
    name: 'WatchlistMoviesBloc',
    build: () => WatchlistMoviesBloc(getWatchlistMovies),
    stub: (result) =>
        when(() => getWatchlistMovies.execute())
            .thenAnswer((_) async => result),
    verifyCalled: () => verify(() => getWatchlistMovies.execute()).called(1),
    items: [testWatchlistMovie],
  );

  searchListBlocTests<Movie>(
    name: 'SearchMoviesBloc',
    build: () => SearchMoviesBloc(searchMovies),
    stub: (query, result, {delay = Duration.zero}) =>
        when(() => searchMovies.execute(query)).thenAnswer((_) async {
          await Future.delayed(delay);
          return result;
        }),
    verifyCalled: (query) =>
        verify(() => searchMovies.execute(query)).called(1),
    items: testMovieList,
  );
}
