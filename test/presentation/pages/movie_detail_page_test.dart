import 'package:bloc_test/bloc_test.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/bloc/movie/movie_detail/movie_detail_bloc.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/mock_blocs.dart';

void main() {
  late MockMovieDetailBloc mockBloc;

  setUp(() {
    mockBloc = MockMovieDetailBloc();
  });

  Widget makeTestableWidget(Widget body) {
    return BlocProvider<MovieDetailBloc>.value(
      value: mockBloc,
      child: MaterialApp(home: body),
    );
  }

  MovieDetailState loadedState({
    bool isAdded = false,
    String watchlistMessage = '',
  }) {
    return MovieDetailState(
      movieState: RequestState.loaded,
      movie: testMovieDetail,
      recommendationState: RequestState.loaded,
      recommendations: testMovieList,
      isAddedToWatchlist: isAdded,
      watchlistMessage: watchlistMessage,
    );
  }

  testWidgets('Page should fetch detail and watchlist status on start', (
    WidgetTester tester,
  ) async {
    when(() => mockBloc.state)
        .thenReturn(const MovieDetailState(movieState: RequestState.loading));

    await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));

    verify(() => mockBloc.add(const FetchMovieDetail(1))).called(1);
    verify(() => mockBloc.add(const LoadMovieWatchlistStatus(1))).called(1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Page should display message when Error', (
    WidgetTester tester,
  ) async {
    when(() => mockBloc.state).thenReturn(
      const MovieDetailState(
        movieState: RequestState.error,
        message: 'Server Failure',
      ),
    );

    await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));

    expect(find.text('Server Failure'), findsOneWidget);
  });

  testWidgets(
    'Watchlist button should display add icon when movie not added to watchlist',
    (WidgetTester tester) async {
      when(() => mockBloc.state).thenReturn(loadedState(isAdded: false));

      await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));

      expect(find.byIcon(Icons.add), findsOneWidget);
    },
  );

  testWidgets(
    'Watchlist button should display check icon when movie is added to watchlist',
    (WidgetTester tester) async {
      when(() => mockBloc.state).thenReturn(loadedState(isAdded: true));

      await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));

      expect(find.byIcon(Icons.check), findsOneWidget);
    },
  );

  testWidgets('Tapping watchlist button should add movie to watchlist', (
    WidgetTester tester,
  ) async {
    when(() => mockBloc.state).thenReturn(loadedState(isAdded: false));

    await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));
    await tester.tap(find.byType(FilledButton));

    verify(() => mockBloc.add(AddMovieToWatchlist(testMovieDetail))).called(1);
  });

  testWidgets(
    'Tapping watchlist button should remove movie when already added',
    (WidgetTester tester) async {
      when(() => mockBloc.state).thenReturn(loadedState(isAdded: true));

      await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));
      await tester.tap(find.byType(FilledButton));

      verify(() => mockBloc.add(RemoveMovieFromWatchlist(testMovieDetail)))
          .called(1);
    },
  );

  testWidgets('Page should display Snackbar when added to watchlist', (
    WidgetTester tester,
  ) async {
    whenListen(
      mockBloc,
      Stream.value(
        loadedState(
          isAdded: true,
          watchlistMessage: MovieDetailBloc.watchlistAddSuccessMessage,
        ),
      ),
      initialState: loadedState(),
    );

    await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Added to Watchlist'), findsOneWidget);
  });

  testWidgets('Page should display AlertDialog when add to watchlist failed', (
    WidgetTester tester,
  ) async {
    whenListen(
      mockBloc,
      Stream.value(loadedState(watchlistMessage: 'Failed')),
      initialState: loadedState(),
    );

    await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));
    await tester.pump();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
  });

  testWidgets('Page should display recommendation error message', (
    WidgetTester tester,
  ) async {
    when(() => mockBloc.state).thenReturn(
      MovieDetailState(
        movieState: RequestState.loaded,
        movie: testMovieDetail,
        recommendationState: RequestState.error,
        message: 'Failed to load recommendations',
      ),
    );

    await tester.pumpWidget(makeTestableWidget(MovieDetailPage(id: 1)));

    expect(find.text('Failed to load recommendations'), findsOneWidget);
  });
}
