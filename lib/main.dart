import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/firebase_setup.dart';
import 'package:ditonton/common/utils.dart';
import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_season_detail/tv_season_detail_bloc.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/on_the_air_tvs_page.dart';
import 'package:ditonton/presentation/pages/popular_tvs_page.dart';
import 'package:ditonton/presentation/pages/search_tv_page.dart';
import 'package:ditonton/presentation/pages/top_rated_tvs_page.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tvs_page.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ditonton/injection.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final analyticsObserver = await setUpFirebase();
  await di.init();
  runApp(MyApp(analyticsObserver: analyticsObserver));
}

class MyApp extends StatelessWidget {
  /// Observer Firebase Analytics untuk mencatat halaman yang dibuka.
  /// `null` di test dan di platform tanpa Firebase.
  final NavigatorObserver? analyticsObserver;

  const MyApp({super.key, this.analyticsObserver});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // movie
        BlocProvider(create: (_) => di.locator<NowPlayingMoviesBloc>()),
        BlocProvider(create: (_) => di.locator<PopularMoviesBloc>()),
        BlocProvider(create: (_) => di.locator<TopRatedMoviesBloc>()),
        BlocProvider(create: (_) => di.locator<WatchlistMoviesBloc>()),
        BlocProvider(create: (_) => di.locator<SearchMoviesBloc>()),
        BlocProvider(create: (_) => di.locator<MovieDetailBloc>()),
        // tv series
        BlocProvider(create: (_) => di.locator<OnTheAirTvsBloc>()),
        BlocProvider(create: (_) => di.locator<PopularTvsBloc>()),
        BlocProvider(create: (_) => di.locator<TopRatedTvsBloc>()),
        BlocProvider(create: (_) => di.locator<WatchlistTvsBloc>()),
        BlocProvider(create: (_) => di.locator<SearchTvsBloc>()),
        BlocProvider(create: (_) => di.locator<TvDetailBloc>()),
        BlocProvider(create: (_) => di.locator<TvSeasonDetailBloc>()),
      ],
      child: MaterialApp(
        title: 'Ditonton',
        theme: ThemeData.dark().copyWith(
          colorScheme: kColorScheme,
          primaryColor: kRichBlack,
          scaffoldBackgroundColor: kRichBlack,
          textTheme: kTextTheme,
          drawerTheme: kDrawerTheme,
        ),
        home: HomeMoviePage(),
        navigatorObservers: [routeObserver, ?analyticsObserver],
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case HomeMoviePage.routeName:
              return MaterialPageRoute(
                builder: (_) => HomeMoviePage(),
                settings: settings,
              );
            case HomeTvPage.routeName:
              return MaterialPageRoute(
                builder: (_) => HomeTvPage(),
                settings: settings,
              );
            case OnTheAirTvsPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => OnTheAirTvsPage(),
                settings: settings,
              );
            case PopularTvsPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => PopularTvsPage(),
                settings: settings,
              );
            case TopRatedTvsPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => TopRatedTvsPage(),
                settings: settings,
              );
            // Di web, refresh / hot restart membuka ulang route dari URL tanpa
            // arguments, jadi arguments dicek dulu sebelum dipakai.
            case TvDetailPage.routeName:
              final args = settings.arguments;
              if (args is! int) {
                return MaterialPageRoute(builder: (_) => HomeTvPage());
              }
              return MaterialPageRoute(
                builder: (_) => TvDetailPage(id: args),
                settings: settings,
              );
            case TvSeasonDetailPage.routeName:
              final args = settings.arguments;
              if (args is! TvSeasonDetailArgs) {
                return MaterialPageRoute(builder: (_) => HomeTvPage());
              }
              return MaterialPageRoute(
                builder: (_) => TvSeasonDetailPage(args: args),
                settings: settings,
              );
            case SearchTvPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => SearchTvPage(),
                settings: settings,
              );
            case WatchlistTvsPage.routeName:
              return MaterialPageRoute(
                builder: (_) => WatchlistTvsPage(),
                settings: settings,
              );
            case PopularMoviesPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => PopularMoviesPage(),
                settings: settings,
              );
            case TopRatedMoviesPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => TopRatedMoviesPage(),
                settings: settings,
              );
            case MovieDetailPage.routeName:
              final args = settings.arguments;
              if (args is! int) {
                return MaterialPageRoute(builder: (_) => HomeMoviePage());
              }
              return MaterialPageRoute(
                builder: (_) => MovieDetailPage(id: args),
                settings: settings,
              );
            case SearchPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => SearchPage(),
                settings: settings,
              );
            case WatchlistMoviesPage.routeName:
              return MaterialPageRoute(
                builder: (_) => WatchlistMoviesPage(),
                settings: settings,
              );
            case AboutPage.routeName:
              return MaterialPageRoute(
                builder: (_) => AboutPage(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) {
                  return Scaffold(
                    body: Center(child: Text('Page not found :(')),
                  );
                },
              );
          }
        },
      ),
    );
  }
}
