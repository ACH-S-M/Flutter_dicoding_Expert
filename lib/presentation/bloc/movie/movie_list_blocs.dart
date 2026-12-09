import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/get_now_playing_movies.dart';
import 'package:ditonton/domain/usecases/get_popular_movies.dart';
import 'package:ditonton/domain/usecases/get_top_rated_movies.dart';
import 'package:ditonton/domain/usecases/get_watchlist_movies.dart';
import 'package:ditonton/domain/usecases/search_movies.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';

class NowPlayingMoviesBloc extends FetchListBloc<Movie> {
  NowPlayingMoviesBloc(GetNowPlayingMovies usecase) : super(usecase.execute);
}

class PopularMoviesBloc extends FetchListBloc<Movie> {
  PopularMoviesBloc(GetPopularMovies usecase) : super(usecase.execute);
}

class TopRatedMoviesBloc extends FetchListBloc<Movie> {
  TopRatedMoviesBloc(GetTopRatedMovies usecase) : super(usecase.execute);
}

class WatchlistMoviesBloc extends FetchListBloc<Movie> {
  WatchlistMoviesBloc(GetWatchlistMovies usecase) : super(usecase.execute);
}

class SearchMoviesBloc extends SearchListBloc<Movie> {
  SearchMoviesBloc(SearchMovies usecase) : super(usecase.execute);
}
