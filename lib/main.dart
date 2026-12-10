import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/firebase_setup.dart';
import 'package:ditonton/common/utils.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/bloc/tv/tv_season_detail/tv_season_detail_bloc.dart';
import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/on_the_air_tvs_page.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/popular_tvs_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/search_tv_page.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/pages/top_rated_tvs_page.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tvs_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
        BlocProvider(create: (_) => di.locator<OnTheAirTVsBloc>()),
        BlocProvider(create: (_) => di.locator<PopularTVsBloc>()),
        BlocProvider(create: (_) => di.locator<TopRatedTVsBloc>()),
        BlocProvider(create: (_) => di.locator<WatchlistTVsBloc>()),
        BlocProvider(create: (_) => di.locator<SearchTVsBloc>()),
        BlocProvider(create: (_) => di.locator<TVDetailBloc>()),
        BlocProvider(create: (_) => di.locator<TVSeasonDetailBloc>()),
      ],
      child: MaterialApp(
        title: 'Ditonton',
        theme: ThemeData.dark().copyWith(
          colorScheme: appColorScheme,
          primaryColor: richBlack,
          scaffoldBackgroundColor: richBlack,
          textTheme: appTextTheme,
          drawerTheme: appDrawerTheme,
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
            case HomeTVPage.routeName:
              return MaterialPageRoute(
                builder: (_) => HomeTVPage(),
                settings: settings,
              );
            case OnTheAirTVsPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => OnTheAirTVsPage(),
                settings: settings,
              );
            case PopularTVsPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => PopularTVsPage(),
                settings: settings,
              );
            case TopRatedTVsPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => TopRatedTVsPage(),
                settings: settings,
              );
            // Di web, refresh / hot restart membuka ulang route dari URL tanpa
            // arguments, jadi arguments dicek dulu sebelum dipakai.
            case TVDetailPage.routeName:
              final args = settings.arguments;
              if (args is! int) {
                return MaterialPageRoute(builder: (_) => HomeTVPage());
              }
              return MaterialPageRoute(
                builder: (_) => TVDetailPage(id: args),
                settings: settings,
              );
            case TVSeasonDetailPage.routeName:
              final args = settings.arguments;
              if (args is! TVSeasonDetailArgs) {
                return MaterialPageRoute(builder: (_) => HomeTVPage());
              }
              return MaterialPageRoute(
                builder: (_) => TVSeasonDetailPage(args: args),
                settings: settings,
              );
            case SearchTVPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => SearchTVPage(),
                settings: settings,
              );
            case WatchlistTVsPage.routeName:
              return MaterialPageRoute(
                builder: (_) => WatchlistTVsPage(),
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
