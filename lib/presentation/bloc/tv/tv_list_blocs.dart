import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/usecases/get_on_the_air_tvs.dart';
import 'package:ditonton/domain/usecases/get_popular_tvs.dart';
import 'package:ditonton/domain/usecases/get_top_rated_tvs.dart';
import 'package:ditonton/domain/usecases/get_watchlist_tvs.dart';
import 'package:ditonton/domain/usecases/search_tvs.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';

class OnTheAirTvsBloc extends FetchListBloc<Tv> {
  OnTheAirTvsBloc(GetOnTheAirTvs usecase) : super(usecase.execute);
}

class PopularTvsBloc extends FetchListBloc<Tv> {
  PopularTvsBloc(GetPopularTvs usecase) : super(usecase.execute);
}

class TopRatedTvsBloc extends FetchListBloc<Tv> {
  TopRatedTvsBloc(GetTopRatedTvs usecase) : super(usecase.execute);
}

class WatchlistTvsBloc extends FetchListBloc<Tv> {
  WatchlistTvsBloc(GetWatchlistTvs usecase) : super(usecase.execute);
}

class SearchTvsBloc extends SearchListBloc<Tv> {
  SearchTvsBloc(SearchTvs usecase) : super(usecase.execute);
}
