import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/common/utils.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/mock_blocs.dart';
import '../../helpers/navigation_helper.dart';

/// Navigasi dan state yang jarang muncul di halaman-halaman movie.
void main() {
  group('HomeMoviePage navigation', () {
    late MockNowPlayingMoviesBloc nowPlayingBloc;
    late MockPopularMoviesBloc popularBloc;
    late MockTopRatedMoviesBloc topRatedBloc;

    setUp(() {
      nowPlayingBloc = MockNowPlayingMoviesBloc();
      popularBloc = MockPopularMoviesBloc();
      topRatedBloc = MockTopRatedMoviesBloc();
      final loaded = ListLoaded<Movie>(testMovieList);
      when(() => nowPlayingBloc.state).thenReturn(loaded);
      when(() => popularBloc.state).thenReturn(loaded);
      when(() => topRatedBloc.state).thenReturn(loaded);
    });

    Future<void> pumpHome(WidgetTester tester) {
      return tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NowPlayingMoviesBloc>.value(value: nowPlayingBloc),
            BlocProvider<PopularMoviesBloc>.value(value: popularBloc),
            BlocProvider<TopRatedMoviesBloc>.value(value: topRatedBloc),
          ],
          child: const MaterialApp(
            home: HomeMoviePage(),
            onGenerateRoute: stubRoute,
          ),
        ),
      );
    }

    testWidgets('search button should open the search page', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.byIcon(Icons.search));
      await pumpRouteTransition(tester);

      expect(findRoute(SearchPage.routeName), findsOneWidget);
    });

    testWidgets('See More should open popular and top rated pages', (
      tester,
    ) async {
      await pumpHome(tester);
      final seeMore = find.text('See More');

      await tester.tap(seeMore.first);
      await pumpRouteTransition(tester);
      expect(findRoute(PopularMoviesPage.routeName), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await pumpRouteTransition(tester);
      await tester.ensureVisible(seeMore.last);
      await tester.tap(seeMore.last);
      await pumpRouteTransition(tester);
      expect(findRoute(TopRatedMoviesPage.routeName), findsOneWidget);
    });

    testWidgets('tapping a poster should open the movie detail', (
      tester,
    ) async {
      await pumpHome(tester);

      await tester.tap(
        find
            .descendant(
              of: find.byType(MovieList).first,
              matching: find.byType(InkWell),
            )
            .first,
      );
      await pumpRouteTransition(tester);

      expect(
        findRoute(MovieDetailPage.routeName, testMovie.id),
        findsOneWidget,
      );
    });
  });

  group('MovieDetailPage', () {
    late MockMovieDetailBloc bloc;

    setUp(() => bloc = MockMovieDetailBloc());

    MovieDetail movieDetail({int runtime = 120}) => MovieDetail(
      adult: false,
      backdropPath: 'backdropPath',
      genres: const [
        Genre(id: 1, name: 'Action'),
        Genre(id: 2, name: 'Drama'),
      ],
      id: 1,
      originalTitle: 'originalTitle',
      overview: 'overview',
      posterPath: 'posterPath',
      releaseDate: 'releaseDate',
      runtime: runtime,
      title: 'title',
      voteAverage: 1,
      voteCount: 1,
    );

    void arrange({
      MovieDetail? movie,
      RequestState recommendationState = RequestState.loaded,
    }) {
      when(() => bloc.state).thenReturn(
        MovieDetailState(
          movieState: RequestState.loaded,
          movie: movie ?? movieDetail(),
          recommendationState: recommendationState,
          recommendations: testMovieList,
        ),
      );
    }

    /// Membuka detail di atas halaman '/' agar tombol kembali bisa diuji.
    Future<void> pumpDetail(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider<MovieDetailBloc>.value(
          value: bloc,
          child: MaterialApp(
            initialRoute: MovieDetailPage.routeName,
            onGenerateRoute: (settings) =>
                settings.name == MovieDetailPage.routeName
                ? MaterialPageRoute(
                    builder: (_) =>
                        MovieDetailPage(id: settings.arguments as int? ?? 1),
                  )
                : stubRoute(settings),
          ),
        ),
      );
    }

    Finder inSheet(Finder finder) => find.descendant(
      of: find.byType(DraggableScrollableSheet),
      matching: finder,
    );

    testWidgets('should show genres and duration in hours and minutes', (
      tester,
    ) async {
      arrange();
      await pumpDetail(tester);

      expect(find.text('Action, Drama'), findsOneWidget);
      expect(find.text('2h 0m'), findsOneWidget);
    });

    testWidgets('should show only minutes for movies under one hour', (
      tester,
    ) async {
      arrange(movie: movieDetail(runtime: 45));
      await pumpDetail(tester);

      expect(find.text('45m'), findsOneWidget);
    });

    testWidgets('should show a spinner while recommendations load', (
      tester,
    ) async {
      arrange(recommendationState: RequestState.loading);
      await pumpDetail(tester);

      expect(inSheet(find.byType(CircularProgressIndicator)), findsOneWidget);
    });

    testWidgets('should show nothing before recommendations are requested', (
      tester,
    ) async {
      arrange(recommendationState: RequestState.empty);
      await pumpDetail(tester);

      expect(inSheet(find.byType(CircularProgressIndicator)), findsNothing);
      expect(inSheet(find.byType(ListView)), findsNothing);
    });

    testWidgets('tapping a recommendation should load that movie', (
      tester,
    ) async {
      arrange();
      await pumpDetail(tester);
      final recommendation = inSheet(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(InkWell),
        ),
      ).first;

      await tester.ensureVisible(recommendation);
      clearInteractions(bloc);
      await tester.tap(recommendation);
      await pumpRouteTransition(tester);

      verify(() => bloc.add(FetchMovieDetail(testMovie.id))).called(1);
    });

    testWidgets('back button should close the detail page', (tester) async {
      arrange();
      await pumpDetail(tester);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await pumpRouteTransition(tester);

      expect(find.byType(MovieDetailPage), findsNothing);
      expect(findRoute('/'), findsOneWidget);
    });
  });

  testWidgets('WatchlistMoviesPage should reload when coming back to it', (
    tester,
  ) async {
    final bloc = MockWatchlistMoviesBloc();
    when(() => bloc.state).thenReturn(ListLoaded<Movie>([testWatchlistMovie]));
    await tester.pumpWidget(
      BlocProvider<WatchlistMoviesBloc>.value(
        value: bloc,
        child: MaterialApp(
          home: const WatchlistMoviesPage(),
          navigatorObservers: [routeObserver],
          onGenerateRoute: stubRoute,
        ),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.pushNamed(MovieDetailPage.routeName, arguments: 1);
    await pumpRouteTransition(tester);
    navigator.pop();
    await pumpRouteTransition(tester);

    verify(() => bloc.add(const FetchListRequested())).called(2);
  });
}
