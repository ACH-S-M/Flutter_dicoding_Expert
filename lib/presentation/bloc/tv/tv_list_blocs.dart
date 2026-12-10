import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/usecases/get_on_the_air_tvs.dart';
import 'package:ditonton/domain/usecases/get_popular_tvs.dart';
import 'package:ditonton/domain/usecases/get_top_rated_tvs.dart';
import 'package:ditonton/domain/usecases/get_watchlist_tvs.dart';
import 'package:ditonton/domain/usecases/search_tvs.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';

class OnTheAirTVsBloc extends FetchListBloc<TV> {
  OnTheAirTVsBloc(GetOnTheAirTVs usecase) : super(usecase.execute);
}

class PopularTVsBloc extends FetchListBloc<TV> {
  PopularTVsBloc(GetPopularTVs usecase) : super(usecase.execute);
}

class TopRatedTVsBloc extends FetchListBloc<TV> {
  TopRatedTVsBloc(GetTopRatedTVs usecase) : super(usecase.execute);
}

class WatchlistTVsBloc extends FetchListBloc<TV> {
  WatchlistTVsBloc(GetWatchlistTVs usecase) : super(usecase.execute);
}

class SearchTVsBloc extends SearchListBloc<TV> {
  SearchTVsBloc(SearchTVs usecase) : super(usecase.execute);
}
