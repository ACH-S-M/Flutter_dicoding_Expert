import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_season_detail_page.dart';
import 'package:ditonton/presentation/provider/tv_detail_notifier.dart';
import 'package:ditonton/presentation/provider/tv_season_detail_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import 'tv_detail_page_test.mocks.dart';

@GenerateMocks([TvDetailNotifier, TvSeasonDetailNotifier])
void main() {
  late MockTvDetailNotifier mockNotifier;
  late MockTvSeasonDetailNotifier mockSeasonNotifier;

  setUp(() {
    mockNotifier = MockTvDetailNotifier();
    mockSeasonNotifier = MockTvSeasonDetailNotifier();
  });

  Widget makeTestableWidget(Widget body) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TvDetailNotifier>.value(value: mockNotifier),
        ChangeNotifierProvider<TvSeasonDetailNotifier>.value(
            value: mockSeasonNotifier),
      ],
      child: MaterialApp(
        home: body,
        onGenerateRoute: (settings) {
          if (settings.name == TvSeasonDetailPage.ROUTE_NAME) {
            return MaterialPageRoute(
              builder: (_) => TvSeasonDetailPage(
                  args: settings.arguments as TvSeasonDetailArgs),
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

  void arrangeLoaded({bool isAdded = false, List<Tv> recommendations = testTvList}) {
    when(mockNotifier.tvState).thenReturn(RequestState.Loaded);
    when(mockNotifier.tv).thenReturn(testTvDetail);
    when(mockNotifier.recommendationState).thenReturn(RequestState.Loaded);
    when(mockNotifier.tvRecommendations).thenReturn(recommendations);
    when(mockNotifier.isAddedToWatchlist).thenReturn(isAdded);
    when(mockNotifier.message).thenReturn('');
  }

  group('TvDetailPage', () {
    testWidgets('should display progress bar when loading', (tester) async {
      when(mockNotifier.tvState).thenReturn(RequestState.Loading);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display error message when Error', (tester) async {
      when(mockNotifier.tvState).thenReturn(RequestState.Error);
      when(mockNotifier.message).thenReturn('Server Failure');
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
      verify(mockNotifier.fetchTvDetail(1));
      verify(mockNotifier.loadWatchlistStatus(1));
    });

    testWidgets('should show add icon when not added to watchlist',
        (tester) async {
      arrangeLoaded(isAdded: false);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should show check icon when added to watchlist',
        (tester) async {
      arrangeLoaded(isAdded: true);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('should display Snackbar when added to watchlist',
        (tester) async {
      arrangeLoaded(isAdded: false);
      when(mockNotifier.watchlistMessage).thenReturn('Added to Watchlist');
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

      await tester.tap(find.byKey(const Key('watchlist_button')));
      await tester.pump();

      verify(mockNotifier.addWatchlist(testTvDetail));
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Added to Watchlist'), findsOneWidget);
    });

    testWidgets('should remove from watchlist when already added',
        (tester) async {
      arrangeLoaded(isAdded: true);
      when(mockNotifier.watchlistMessage).thenReturn('Removed from Watchlist');
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

      await tester.tap(find.byKey(const Key('watchlist_button')));
      await tester.pump();

      verify(mockNotifier.removeFromWatchlist(testTvDetail));
      expect(find.text('Removed from Watchlist'), findsOneWidget);
    });

    testWidgets('should display AlertDialog when add to watchlist failed',
        (tester) async {
      arrangeLoaded(isAdded: false);
      when(mockNotifier.watchlistMessage).thenReturn('Failed');
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

      await tester.tap(find.byKey(const Key('watchlist_button')));
      await tester.pump();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('should show text when there are no recommendations',
        (tester) async {
      arrangeLoaded(recommendations: const []);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));
      expect(find.text('No recommendations yet.'), findsOneWidget);
    });

    testWidgets('should open season detail page when a season is tapped',
        (tester) async {
      arrangeLoaded();
      when(mockSeasonNotifier.state).thenReturn(RequestState.Loading);
      await tester.pumpWidget(makeTestableWidget(const TvDetailPage(id: 1)));

      await tester.ensureVisible(find.byType(SeasonCard));
      await tester.tap(find.byType(SeasonCard));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(TvSeasonDetailPage), findsOneWidget);
      verify(mockSeasonNotifier.fetchSeasonDetail(1, 1));
    });
  });

  group('TvSeasonDetailPage', () {
    const args = TvSeasonDetailArgs(tvId: 1, seasonNumber: 1, tvName: 'Name');

    testWidgets('should display progress bar when loading', (tester) async {
      when(mockSeasonNotifier.state).thenReturn(RequestState.Loading);
      await tester
          .pumpWidget(makeTestableWidget(const TvSeasonDetailPage(args: args)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display season info and episodes when loaded',
        (tester) async {
      useSmallScreen(tester);
      when(mockSeasonNotifier.state).thenReturn(RequestState.Loaded);
      when(mockSeasonNotifier.seasonDetail).thenReturn(testSeasonDetail);
      await tester
          .pumpWidget(makeTestableWidget(const TvSeasonDetailPage(args: args)));

      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('1 Episodes'), findsOneWidget);
      expect(find.text('Season overview'), findsOneWidget);
      expect(find.byType(EpisodeCard), findsOneWidget);
      expect(find.text('Episode 1'), findsOneWidget);
      expect(find.text('Chapter One'), findsOneWidget);
      expect(find.text('Episode overview'), findsOneWidget);
    });

    testWidgets('should display empty message when season has no episodes',
        (tester) async {
      when(mockSeasonNotifier.state).thenReturn(RequestState.Loaded);
      when(mockSeasonNotifier.seasonDetail).thenReturn(const SeasonDetail(
        id: 1,
        name: 'Specials',
        overview: '',
        posterPath: null,
        airDate: null,
        seasonNumber: 0,
        episodes: [],
      ));
      await tester
          .pumpWidget(makeTestableWidget(const TvSeasonDetailPage(args: args)));
      expect(find.byKey(const Key('empty_message')), findsOneWidget);
    });

    testWidgets('should display error message when Error', (tester) async {
      when(mockSeasonNotifier.state).thenReturn(RequestState.Error);
      when(mockSeasonNotifier.message).thenReturn('Server Failure');
      await tester
          .pumpWidget(makeTestableWidget(const TvSeasonDetailPage(args: args)));
      expect(find.text('Server Failure'), findsOneWidget);
    });
  });
}
