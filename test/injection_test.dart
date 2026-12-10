import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_season_detail/tv_season_detail_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() async {
    await di.locator.reset();
    await di.init();
  });

  test('should resolve every BLoC with all of its dependencies', () {
    expect(di.locator<NowPlayingMoviesBloc>(), isA<NowPlayingMoviesBloc>());
    expect(di.locator<PopularMoviesBloc>(), isA<PopularMoviesBloc>());
    expect(di.locator<TopRatedMoviesBloc>(), isA<TopRatedMoviesBloc>());
    expect(di.locator<WatchlistMoviesBloc>(), isA<WatchlistMoviesBloc>());
    expect(di.locator<SearchMoviesBloc>(), isA<SearchMoviesBloc>());
    expect(di.locator<MovieDetailBloc>(), isA<MovieDetailBloc>());
    expect(di.locator<OnTheAirTVsBloc>(), isA<OnTheAirTVsBloc>());
    expect(di.locator<PopularTVsBloc>(), isA<PopularTVsBloc>());
    expect(di.locator<TopRatedTVsBloc>(), isA<TopRatedTVsBloc>());
    expect(di.locator<WatchlistTVsBloc>(), isA<WatchlistTVsBloc>());
    expect(di.locator<SearchTVsBloc>(), isA<SearchTVsBloc>());
    expect(di.locator<TVDetailBloc>(), isA<TVDetailBloc>());
    expect(di.locator<TVSeasonDetailBloc>(), isA<TVSeasonDetailBloc>());
  });

  test('should create a new BLoC instance on every lookup', () {
    expect(
      identical(di.locator<MovieDetailBloc>(), di.locator<MovieDetailBloc>()),
      isFalse,
    );
  });
}
