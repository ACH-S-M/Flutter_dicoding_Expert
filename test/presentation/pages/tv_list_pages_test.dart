import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/on_the_air_tvs_page.dart';
import 'package:ditonton/presentation/pages/popular_tvs_page.dart';
import 'package:ditonton/presentation/pages/search_tv_page.dart';
import 'package:ditonton/presentation/pages/top_rated_tvs_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tvs_page.dart';
import 'package:ditonton/presentation/provider/on_the_air_tvs_notifier.dart';
import 'package:ditonton/presentation/provider/popular_tvs_notifier.dart';
import 'package:ditonton/presentation/provider/top_rated_tvs_notifier.dart';
import 'package:ditonton/presentation/provider/tv_list_notifier.dart';
import 'package:ditonton/presentation/provider/tv_search_notifier.dart';
import 'package:ditonton/presentation/provider/watchlist_tv_notifier.dart';
import 'package:ditonton/presentation/widgets/tv_card_list.dart';
import 'package:ditonton/common/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import 'tv_list_pages_test.mocks.dart';

@GenerateMocks([
  TvListNotifier,
  OnTheAirTvsNotifier,
  PopularTvsNotifier,
  TopRatedTvsNotifier,
  WatchlistTvNotifier,
  TvSearchNotifier,
])
void main() {
  Widget makeTestableWidget<T extends ChangeNotifier>(T notifier, Widget body) {
    return ChangeNotifierProvider<T>.value(
      value: notifier,
      child: MaterialApp(
        home: body,
        navigatorObservers: [routeObserver],
      ),
    );
  }

  /// Simulasi layar HP kecil (320x568) untuk memastikan tidak ada overflow.
  void useSmallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  group('HomeTvPage', () {
    late MockTvListNotifier mockNotifier;

    setUp(() => mockNotifier = MockTvListNotifier());

    void arrange(RequestState state, {List<Tv> tvs = testTvList}) {
      when(mockNotifier.onTheAirState).thenReturn(state);
      when(mockNotifier.popularTvsState).thenReturn(state);
      when(mockNotifier.topRatedTvsState).thenReturn(state);
      when(mockNotifier.onTheAirTvs).thenReturn(tvs);
      when(mockNotifier.popularTvs).thenReturn(tvs);
      when(mockNotifier.topRatedTvs).thenReturn(tvs);
      when(mockNotifier.message).thenReturn('Failed');
    }

    testWidgets('should display progress bars when loading', (tester) async {
      arrange(RequestState.Loading);
      await tester.pumpWidget(makeTestableWidget<TvListNotifier>(
          mockNotifier, const HomeTvPage()));
      expect(find.byType(CircularProgressIndicator), findsNWidgets(3));
    });

    testWidgets('should display three sections with TV lists when loaded',
        (tester) async {
      useSmallScreen(tester);
      arrange(RequestState.Loaded);
      await tester.pumpWidget(makeTestableWidget<TvListNotifier>(
          mockNotifier, const HomeTvPage()));
      expect(find.text('On The Air'), findsOneWidget);
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Top Rated'), findsOneWidget);
      expect(find.byType(TvList), findsNWidgets(3));
      verify(mockNotifier.fetchOnTheAirTvs());
      verify(mockNotifier.fetchPopularTvs());
      verify(mockNotifier.fetchTopRatedTvs());
    });

    testWidgets('should display error text when failed', (tester) async {
      arrange(RequestState.Error);
      await tester.pumpWidget(makeTestableWidget<TvListNotifier>(
          mockNotifier, const HomeTvPage()));
      expect(find.text('Failed'), findsNWidgets(3));
    });
  });

  group('category pages', () {
    testWidgets('OnTheAirTvsPage should display progress bar when loading',
        (tester) async {
      final notifier = MockOnTheAirTvsNotifier();
      when(notifier.state).thenReturn(RequestState.Loading);
      when(notifier.tvs).thenReturn(<Tv>[]);
      when(notifier.message).thenReturn('');
      await tester.pumpWidget(makeTestableWidget<OnTheAirTvsNotifier>(
          notifier, const OnTheAirTvsPage()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('On The Air TV Series'), findsOneWidget);
    });

    testWidgets('OnTheAirTvsPage should display list when loaded',
        (tester) async {
      useSmallScreen(tester);
      final notifier = MockOnTheAirTvsNotifier();
      when(notifier.state).thenReturn(RequestState.Loaded);
      when(notifier.tvs).thenReturn(testTvList);
      when(notifier.message).thenReturn('');
      await tester.pumpWidget(makeTestableWidget<OnTheAirTvsNotifier>(
          notifier, const OnTheAirTvsPage()));
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(TvCard), findsOneWidget);
    });

    testWidgets('PopularTvsPage should display list when loaded',
        (tester) async {
      final notifier = MockPopularTvsNotifier();
      when(notifier.state).thenReturn(RequestState.Loaded);
      when(notifier.tvs).thenReturn(testTvList);
      when(notifier.message).thenReturn('');
      await tester.pumpWidget(makeTestableWidget<PopularTvsNotifier>(
          notifier, const PopularTvsPage()));
      expect(find.byType(TvCard), findsOneWidget);
      expect(find.text('Popular TV Series'), findsOneWidget);
    });

    testWidgets('PopularTvsPage should display error message when Error',
        (tester) async {
      final notifier = MockPopularTvsNotifier();
      when(notifier.state).thenReturn(RequestState.Error);
      when(notifier.tvs).thenReturn(<Tv>[]);
      when(notifier.message).thenReturn('Error message');
      await tester.pumpWidget(makeTestableWidget<PopularTvsNotifier>(
          notifier, const PopularTvsPage()));
      expect(find.byKey(const Key('error_message')), findsOneWidget);
      expect(find.text('Error message'), findsOneWidget);
    });

    testWidgets('TopRatedTvsPage should display list when loaded',
        (tester) async {
      final notifier = MockTopRatedTvsNotifier();
      when(notifier.state).thenReturn(RequestState.Loaded);
      when(notifier.tvs).thenReturn(testTvList);
      when(notifier.message).thenReturn('');
      await tester.pumpWidget(makeTestableWidget<TopRatedTvsNotifier>(
          notifier, const TopRatedTvsPage()));
      expect(find.byType(TvCard), findsOneWidget);
      expect(find.text('Top Rated TV Series'), findsOneWidget);
    });

    testWidgets('TopRatedTvsPage should show default text on empty error',
        (tester) async {
      final notifier = MockTopRatedTvsNotifier();
      when(notifier.state).thenReturn(RequestState.Error);
      when(notifier.tvs).thenReturn(<Tv>[]);
      when(notifier.message).thenReturn('');
      await tester.pumpWidget(makeTestableWidget<TopRatedTvsNotifier>(
          notifier, const TopRatedTvsPage()));
      expect(find.text('Failed to load data'), findsOneWidget);
    });
  });

  group('WatchlistTvsPage', () {
    testWidgets('should display watchlist items', (tester) async {
      final notifier = MockWatchlistTvNotifier();
      when(notifier.state).thenReturn(RequestState.Loaded);
      when(notifier.tvs).thenReturn([testWatchlistTv]);
      when(notifier.message).thenReturn('');
      await tester.pumpWidget(makeTestableWidget<WatchlistTvNotifier>(
          notifier, const WatchlistTvsPage()));
      expect(find.byType(TvCard), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
    });

    testWidgets('should display empty message when watchlist is empty',
        (tester) async {
      final notifier = MockWatchlistTvNotifier();
      when(notifier.state).thenReturn(RequestState.Loaded);
      when(notifier.tvs).thenReturn(<Tv>[]);
      when(notifier.message).thenReturn('');
      await tester.pumpWidget(makeTestableWidget<WatchlistTvNotifier>(
          notifier, const WatchlistTvsPage()));
      expect(find.byKey(const Key('empty_message')), findsOneWidget);
    });
  });

  group('SearchTvPage', () {
    late MockTvSearchNotifier notifier;

    setUp(() => notifier = MockTvSearchNotifier());

    testWidgets('should call search when a query is submitted',
        (tester) async {
      when(notifier.state).thenReturn(RequestState.Empty);
      await tester.pumpWidget(
          makeTestableWidget<TvSearchNotifier>(notifier, const SearchTvPage()));
      await tester.enterText(
          find.byKey(const Key('search_tv_field')), 'breaking bad');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      verify(notifier.fetchTvSearch('breaking bad'));
    });

    testWidgets('should not call search for an empty query', (tester) async {
      when(notifier.state).thenReturn(RequestState.Empty);
      await tester.pumpWidget(
          makeTestableWidget<TvSearchNotifier>(notifier, const SearchTvPage()));
      await tester.enterText(find.byKey(const Key('search_tv_field')), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      verifyNever(notifier.fetchTvSearch(any));
    });

    testWidgets('should display progress bar when loading', (tester) async {
      when(notifier.state).thenReturn(RequestState.Loading);
      await tester.pumpWidget(
          makeTestableWidget<TvSearchNotifier>(notifier, const SearchTvPage()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display results when loaded', (tester) async {
      useSmallScreen(tester);
      when(notifier.state).thenReturn(RequestState.Loaded);
      when(notifier.searchResult).thenReturn(testTvList);
      await tester.pumpWidget(
          makeTestableWidget<TvSearchNotifier>(notifier, const SearchTvPage()));
      expect(find.byType(TvCard), findsOneWidget);
    });

    testWidgets('should display empty message when there is no result',
        (tester) async {
      when(notifier.state).thenReturn(RequestState.Loaded);
      when(notifier.searchResult).thenReturn(<Tv>[]);
      await tester.pumpWidget(
          makeTestableWidget<TvSearchNotifier>(notifier, const SearchTvPage()));
      expect(find.byKey(const Key('empty_message')), findsOneWidget);
    });

    testWidgets('should display error message when Error', (tester) async {
      when(notifier.state).thenReturn(RequestState.Error);
      when(notifier.message).thenReturn('Failed to connect to the network');
      await tester.pumpWidget(
          makeTestableWidget<TvSearchNotifier>(notifier, const SearchTvPage()));
      expect(find.text('Failed to connect to the network'), findsOneWidget);
    });
  });
}
