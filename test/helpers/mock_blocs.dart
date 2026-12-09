import 'package:bloc_test/bloc_test.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_season_detail/tv_season_detail_bloc.dart';

// Mock BLoC (bloc_test) untuk widget test halaman.

class MockNowPlayingMoviesBloc
    extends MockBloc<FetchListEvent, ListState<Movie>>
    implements NowPlayingMoviesBloc {}

class MockPopularMoviesBloc extends MockBloc<FetchListEvent, ListState<Movie>>
    implements PopularMoviesBloc {}

class MockTopRatedMoviesBloc extends MockBloc<FetchListEvent, ListState<Movie>>
    implements TopRatedMoviesBloc {}

class MockWatchlistMoviesBloc extends MockBloc<FetchListEvent, ListState<Movie>>
    implements WatchlistMoviesBloc {}

class MockSearchMoviesBloc extends MockBloc<SearchEvent, ListState<Movie>>
    implements SearchMoviesBloc {}

class MockMovieDetailBloc extends MockBloc<MovieDetailEvent, MovieDetailState>
    implements MovieDetailBloc {}

class MockOnTheAirTvsBloc extends MockBloc<FetchListEvent, ListState<Tv>>
    implements OnTheAirTvsBloc {}

class MockPopularTvsBloc extends MockBloc<FetchListEvent, ListState<Tv>>
    implements PopularTvsBloc {}

class MockTopRatedTvsBloc extends MockBloc<FetchListEvent, ListState<Tv>>
    implements TopRatedTvsBloc {}

class MockWatchlistTvsBloc extends MockBloc<FetchListEvent, ListState<Tv>>
    implements WatchlistTvsBloc {}

class MockSearchTvsBloc extends MockBloc<SearchEvent, ListState<Tv>>
    implements SearchTvsBloc {}

class MockTvDetailBloc extends MockBloc<TvDetailEvent, TvDetailState>
    implements TvDetailBloc {}

class MockTvSeasonDetailBloc
    extends MockBloc<TvSeasonDetailEvent, TvSeasonDetailState>
    implements TvSeasonDetailBloc {}
