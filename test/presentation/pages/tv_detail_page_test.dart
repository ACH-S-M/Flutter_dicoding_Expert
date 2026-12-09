import 'package:bloc_test/bloc_test.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/tv/tv_detail/tv_detail_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_season_detail/tv_season_detail_bloc.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/mock_blocs.dart';

void main() {
  late MockTvDetailBloc mockBloc;
  late MockTvSeasonDetailBloc mockSeasonBloc;

  setUp(() {
    mockBloc = MockTvDetailBloc();
    mockSeasonBloc = MockTvSeasonDetailBloc();
  });

  Widget makeTestableWidget(Widget body) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TvDetailBloc>.value(value: mockBloc),
        BlocProvider<TvSeasonDetailBloc>.value(value: mockSeasonBloc),
      ],
      child: MaterialApp(
        home: body,
        onGenerateRoute: (settings) {
          if (settings.name == TvSeasonDetailPage.routeName) {
            return MaterialPageRoute(
              builder: (_) => TvSeasonDetailPage(
                args: settings.arguments as TvSeasonDetailArgs,
              ),
            );
          }
          return null;
        },
      ),
    );
  }

  void useSmallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  TvDetailState loadedState({
    bool isAdded = false,
    List<Tv> recommendations = testTvList,
    String watchlistMessage = '',
  }) {
    return TvDetailState(
      tvState: RequestState.loaded,
      tv: testTvDetail,
      recommendationState: RequestState.loaded,
      recommendations: recommendations,
      isAddedToWatchlist: isAdded,
      watchlistMessage: watchlistMessage,
    );
  }

  void arrangeLoaded({
    bool isAdded = false,
    List<Tv> recommendations = testTvList,
  }) {
    when(() => mockBloc.state).thenReturn(
      loadedState(isAdded: isAdded, recommendations: recommendations),
    );
  }

  group('TvDetailPage', () {
    testWidgets('should display progress bar when loading', (tester) async {
      when(() => mockBloc.state)
          .thenReturn(const TvDetailState(tvState: RequestState.loading));
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display error message when Error', (tester) async {
      when(() => mockBloc.state).thenReturn(
        const TvDetailState(
          tvState: RequestState.error,
          message: 'Server Failure',
        ),
      );
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.text('Server Failure'), findsOneWidget);
    });

    testWidgets(
      'should display title, rating, overview, seasons and recommendations',
      (tester) async {
        useSmallScreen(tester);
        arrangeLoaded();
        await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

        expect(find.text('Name'), findsOneWidget);
        expect(find.text('Drama'), findsOneWidget);
        expect(find.text('8.6'), findsOneWidget);
        expect(find.text('4 Seasons'), findsOneWidget);
        expect(find.text('34 Episodes'), findsOneWidget);
        expect(find.text('Overview'), findsWidgets);
        expect(find.byType(SeasonCard), findsOneWidget);
        expect(find.text('Season 1'), findsOneWidget);
        expect(find.text('8 Episodes'), findsOneWidget);
        verify(() => mockBloc.add(const FetchTvDetail(1))).called(1);
        verify(() => mockBloc.add(const LoadTvWatchlistStatus(1))).called(1);
      },
    );

    testWidgets('should show add icon when not added to watchlist', (
      tester,
    ) async {
      arrangeLoaded(isAdded: false);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should show check icon when added to watchlist', (
      tester,
    ) async {
      arrangeLoaded(isAdded: true);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('should add to watchlist when watchlist button is tapped', (
      tester,
    ) async {
      arrangeLoaded(isAdded: false);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

      await tester.tap(find.byKey(const Key('watchlist_button')));

      verify(() => mockBloc.add(AddTvToWatchlist(testTvDetail))).called(1);
    });

    testWidgets('should remove from watchlist when already added', (
      tester,
    ) async {
      arrangeLoaded(isAdded: true);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

      await tester.tap(find.byKey(const Key('watchlist_button')));

      verify(() => mockBloc.add(RemoveTvFromWatchlist(testTvDetail))).called(1);
    });

    testWidgets('should display Snackbar when added to watchlist', (
      tester,
    ) async {
      whenListen(
        mockBloc,
        Stream.value(
          loadedState(
            isAdded: true,
            watchlistMessage: TvDetailBloc.watchlistAddSuccessMessage,
          ),
        ),
        initialState: loadedState(),
      );
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Added to Watchlist'), findsOneWidget);
    });

    testWidgets('should display Snackbar when removed from watchlist', (
      tester,
    ) async {
      whenListen(
        mockBloc,
        Stream.value(
          loadedState(
            watchlistMessage: TvDetailBloc.watchlistRemoveSuccessMessage,
          ),
        ),
        initialState: loadedState(isAdded: true),
      );
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      await tester.pump();

      expect(find.text('Removed from Watchlist'), findsOneWidget);
    });

    testWidgets('should display AlertDialog when add to watchlist failed', (
      tester,
    ) async {
      whenListen(
        mockBloc,
        Stream.value(loadedState(watchlistMessage: 'Failed')),
        initialState: loadedState(),
      );
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      await tester.pump();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('should show text when there are no recommendations', (
      tester,
    ) async {
      arrangeLoaded(recommendations: const []);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.text('No recommendations yet.'), findsOneWidget);
    });

    testWidgets('should open season detail page when a season is tapped', (
      tester,
    ) async {
      arrangeLoaded();
      when(() => mockSeasonBloc.state)
          .thenReturn(const TvSeasonDetailLoading());
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

      await tester.ensureVisible(find.byType(SeasonCard));
      await tester.tap(find.byType(SeasonCard));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(TvSeasonDetailPage), findsOneWidget);
      verify(
        () => mockSeasonBloc.add(
          const FetchTvSeasonDetail(tvId: 1, seasonNumber: 1),
        ),
      ).called(1);
    });
  });

  group('TvSeasonDetailPage', () {
    const args = TvSeasonDetailArgs(tvId: 1, seasonNumber: 1, tvName: 'Name');

    testWidgets('should display progress bar when loading', (tester) async {
      when(() => mockSeasonBloc.state)
          .thenReturn(const TvSeasonDetailLoading());
      await tester.pumpWidget(
        makeTestableWidget(const TvSeasonDetailPage(args: args)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display season info and episodes when loaded', (
      tester,
    ) async {
      useSmallScreen(tester);
      when(() => mockSeasonBloc.state)
          .thenReturn(const TvSeasonDetailLoaded(testSeasonDetail));
      await tester.pumpWidget(
        makeTestableWidget(const TvSeasonDetailPage(args: args)),
      );

      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('1 Episodes'), findsOneWidget);
      expect(find.text('Season overview'), findsOneWidget);
      expect(find.byType(EpisodeCard), findsOneWidget);
      expect(find.text('Episode 1'), findsOneWidget);
      expect(find.text('Chapter One'), findsOneWidget);
      expect(find.text('Episode overview'), findsOneWidget);
    });

    testWidgets('should display empty message when season has no episodes', (
      tester,
    ) async {
      when(() => mockSeasonBloc.state).thenReturn(
        const TvSeasonDetailLoaded(
          SeasonDetail(
            id: 1,
            name: 'Specials',
            overview: '',
            posterPath: null,
            airDate: null,
            seasonNumber: 0,
            episodes: [],
          ),
        ),
      );
      await tester.pumpWidget(
        makeTestableWidget(const TvSeasonDetailPage(args: args)),
      );
      expect(find.byKey(const Key('empty_message')), findsOneWidget);
    });

    testWidgets('should display error message when Error', (tester) async {
      when(() => mockSeasonBloc.state)
          .thenReturn(const TvSeasonDetailError('Server Failure'));
      await tester.pumpWidget(
        makeTestableWidget(const TvSeasonDetailPage(args: args)),
      );
      expect(find.text('Server Failure'), findsOneWidget);
    });
  });
}
