import 'package:ditonton/common/utils.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';
import 'package:ditonton/presentation/bloc/movie/movie_list_blocs.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/widgets/movie_card_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/mock_blocs.dart';

void main() {
  group('HomeMoviePage', () {
    late MockNowPlayingMoviesBloc nowPlayingBloc;
    late MockPopularMoviesBloc popularBloc;
    late MockTopRatedMoviesBloc topRatedBloc;

    setUp(() {
      nowPlayingBloc = MockNowPlayingMoviesBloc();
      popularBloc = MockPopularMoviesBloc();
      topRatedBloc = MockTopRatedMoviesBloc();
    });

    void arrange(ListState<Movie> state) {
      when(() => nowPlayingBloc.state).thenReturn(state);
      when(() => popularBloc.state).thenReturn(state);
      when(() => topRatedBloc.state).thenReturn(state);
    }

    Widget makeTestableWidget() {
      return MultiBlocProvider(
        providers: [
          BlocProvider<NowPlayingMoviesBloc>.value(value: nowPlayingBloc),
          BlocProvider<PopularMoviesBloc>.value(value: popularBloc),
          BlocProvider<TopRatedMoviesBloc>.value(value: topRatedBloc),
        ],
        child: MaterialApp(home: HomeMoviePage()),
      );
    }

    testWidgets('should request all three lists on start', (tester) async {
      arrange(const ListLoading<Movie>());
      await tester.pumpWidget(makeTestableWidget());
      verify(() => nowPlayingBloc.add(const FetchListRequested())).called(1);
      verify(() => popularBloc.add(const FetchListRequested())).called(1);
      verify(() => topRatedBloc.add(const FetchListRequested())).called(1);
    });

    testWidgets('should display progress bars when loading', (tester) async {
      arrange(const ListLoading<Movie>());
      await tester.pumpWidget(makeTestableWidget());
      expect(find.byType(CircularProgressIndicator), findsNWidgets(3));
    });

    testWidgets('should display three movie lists when loaded',
        (tester) async {
      arrange(ListLoaded<Movie>(testMovieList));
      await tester.pumpWidget(makeTestableWidget());
      expect(find.text('Now Playing'), findsOneWidget);
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Top Rated'), findsOneWidget);
      expect(find.byType(MovieList), findsNWidgets(3));
    });

    testWidgets('should display Failed text when error', (tester) async {
      arrange(const ListError<Movie>('Server Failure'));
      await tester.pumpWidget(makeTestableWidget());
      expect(find.text('Failed'), findsNWidgets(3));
    });
  });

  group('WatchlistMoviesPage', () {
    late MockWatchlistMoviesBloc bloc;

    setUp(() => bloc = MockWatchlistMoviesBloc());

    Widget makeTestableWidget() {
      return BlocProvider<WatchlistMoviesBloc>.value(
        value: bloc,
        child: MaterialApp(
          home: WatchlistMoviesPage(),
          navigatorObservers: [routeObserver],
        ),
      );
    }

    testWidgets('should display watchlist movies', (tester) async {
      when(() => bloc.state)
          .thenReturn(ListLoaded<Movie>([testWatchlistMovie]));
      await tester.pumpWidget(makeTestableWidget());
      verify(() => bloc.add(const FetchListRequested())).called(1);
      expect(find.byType(MovieCard), findsOneWidget);
    });

    testWidgets('should display error message when Error', (tester) async {
      when(() => bloc.state)
          .thenReturn(const ListError<Movie>('Database Failure'));
      await tester.pumpWidget(makeTestableWidget());
      expect(find.byKey(const Key('error_message')), findsOneWidget);
      expect(find.text('Database Failure'), findsOneWidget);
    });
  });

  group('SearchPage', () {
    late MockSearchMoviesBloc bloc;

    setUp(() => bloc = MockSearchMoviesBloc());

    Widget makeTestableWidget() {
      return BlocProvider<SearchMoviesBloc>.value(
        value: bloc,
        child: MaterialApp(home: SearchPage()),
      );
    }

    testWidgets('should submit query to the bloc', (tester) async {
      when(() => bloc.state).thenReturn(const ListEmpty<Movie>());
      await tester.pumpWidget(makeTestableWidget());
      await tester.enterText(find.byType(TextField), 'spiderman');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      verify(() => bloc.add(const SearchQuerySubmitted('spiderman')))
          .called(1);
    });

    testWidgets('should display progress bar when loading', (tester) async {
      when(() => bloc.state).thenReturn(const ListLoading<Movie>());
      await tester.pumpWidget(makeTestableWidget());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display results when loaded', (tester) async {
      when(() => bloc.state).thenReturn(ListLoaded<Movie>(testMovieList));
      await tester.pumpWidget(makeTestableWidget());
      expect(find.byType(MovieCard), findsOneWidget);
    });
  });
}
