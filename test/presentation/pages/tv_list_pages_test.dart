import 'package:ditonton/common/utils.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/bloc/list/search_list_bloc.dart';
import 'package:ditonton/presentation/bloc/tv/tv_list_blocs.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/on_the_air_tvs_page.dart';
import 'package:ditonton/presentation/pages/popular_tvs_page.dart';
import 'package:ditonton/presentation/pages/search_tv_page.dart';
import 'package:ditonton/presentation/pages/top_rated_tvs_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tvs_page.dart';
import 'package:ditonton/presentation/widgets/tv_card_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/mock_blocs.dart';

void main() {
  Widget makeTestableWidget<B extends StateStreamableSource<Object?>>(
    B bloc,
    Widget body,
  ) {
    return BlocProvider<B>.value(
      value: bloc,
      child: MaterialApp(home: body, navigatorObservers: [routeObserver]),
    );
  }

  /// Simulasi layar HP kecil (320x568) untuk memastikan tidak ada overflow.
  void useSmallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  group('HomeTVPage', () {
    late MockOnTheAirTVsBloc onTheAirBloc;
    late MockPopularTVsBloc popularBloc;
    late MockTopRatedTVsBloc topRatedBloc;

    setUp(() {
      onTheAirBloc = MockOnTheAirTVsBloc();
      popularBloc = MockPopularTVsBloc();
      topRatedBloc = MockTopRatedTVsBloc();
    });

    void arrange(ListState<TV> state) {
      when(() => onTheAirBloc.state).thenReturn(state);
      when(() => popularBloc.state).thenReturn(state);
      when(() => topRatedBloc.state).thenReturn(state);
    }

    Widget makeHomeWidget() {
      return MultiBlocProvider(
        providers: [
          BlocProvider<OnTheAirTVsBloc>.value(value: onTheAirBloc),
          BlocProvider<PopularTVsBloc>.value(value: popularBloc),
          BlocProvider<TopRatedTVsBloc>.value(value: topRatedBloc),
        ],
        child: const MaterialApp(home: HomeTVPage()),
      );
    }

    testWidgets('should display progress bars when loading', (tester) async {
      arrange(const ListLoading<TV>());
      await tester.pumpWidget(makeHomeWidget());
      expect(find.byType(CircularProgressIndicator), findsNWidgets(3));
    });

    testWidgets('should display three sections with TV lists when loaded', (
      tester,
    ) async {
      useSmallScreen(tester);
      arrange(const ListLoaded<TV>(testTVList));
      await tester.pumpWidget(makeHomeWidget());
      expect(find.text('On The Air'), findsOneWidget);
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Top Rated'), findsOneWidget);
      expect(find.byType(TVList), findsNWidgets(3));
      verify(() => onTheAirBloc.add(const FetchListRequested())).called(1);
      verify(() => popularBloc.add(const FetchListRequested())).called(1);
      verify(() => topRatedBloc.add(const FetchListRequested())).called(1);
    });

    testWidgets('should display error text when failed', (tester) async {
      arrange(const ListError<TV>('Failed'));
      await tester.pumpWidget(makeHomeWidget());
      expect(find.text('Failed'), findsNWidgets(3));
    });

    testWidgets('should show default text on empty error message', (
      tester,
    ) async {
      arrange(const ListError<TV>(''));
      await tester.pumpWidget(makeHomeWidget());
      expect(find.text('Failed'), findsNWidgets(3));
    });
  });

  group('category pages', () {
    testWidgets('OnTheAirTVsPage should display progress bar when loading', (
      tester,
    ) async {
      final bloc = MockOnTheAirTVsBloc();
      when(() => bloc.state).thenReturn(const ListLoading<TV>());
      await tester.pumpWidget(
        makeTestableWidget<OnTheAirTVsBloc>(bloc, const OnTheAirTVsPage()),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('On The Air TV Series'), findsOneWidget);
      verify(() => bloc.add(const FetchListRequested())).called(1);
    });

    testWidgets('OnTheAirTVsPage should display list when loaded', (
      tester,
    ) async {
      useSmallScreen(tester);
      final bloc = MockOnTheAirTVsBloc();
      when(() => bloc.state).thenReturn(const ListLoaded<TV>(testTVList));
      await tester.pumpWidget(
        makeTestableWidget<OnTheAirTVsBloc>(bloc, const OnTheAirTVsPage()),
      );
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(TVCard), findsOneWidget);
    });

    testWidgets('PopularTVsPage should display list when loaded', (
      tester,
    ) async {
      final bloc = MockPopularTVsBloc();
      when(() => bloc.state).thenReturn(const ListLoaded<TV>(testTVList));
      await tester.pumpWidget(
        makeTestableWidget<PopularTVsBloc>(bloc, const PopularTVsPage()),
      );
      expect(find.byType(TVCard), findsOneWidget);
      expect(find.text('Popular TV Series'), findsOneWidget);
    });

    testWidgets('PopularTVsPage should display error message when Error', (
      tester,
    ) async {
      final bloc = MockPopularTVsBloc();
      when(() => bloc.state).thenReturn(const ListError<TV>('Error message'));
      await tester.pumpWidget(
        makeTestableWidget<PopularTVsBloc>(bloc, const PopularTVsPage()),
      );
      expect(find.byKey(const Key('error_message')), findsOneWidget);
      expect(find.text('Error message'), findsOneWidget);
    });

    testWidgets('TopRatedTVsPage should display list when loaded', (
      tester,
    ) async {
      final bloc = MockTopRatedTVsBloc();
      when(() => bloc.state).thenReturn(const ListLoaded<TV>(testTVList));
      await tester.pumpWidget(
        makeTestableWidget<TopRatedTVsBloc>(bloc, const TopRatedTVsPage()),
      );
      expect(find.byType(TVCard), findsOneWidget);
      expect(find.text('Top Rated TV Series'), findsOneWidget);
    });

    testWidgets('TopRatedTVsPage should show default text on empty error', (
      tester,
    ) async {
      final bloc = MockTopRatedTVsBloc();
      when(() => bloc.state).thenReturn(const ListError<TV>(''));
      await tester.pumpWidget(
        makeTestableWidget<TopRatedTVsBloc>(bloc, const TopRatedTVsPage()),
      );
      expect(find.text('Failed to load data'), findsOneWidget);
    });
  });

  group('WatchlistTVsPage', () {
    testWidgets('should display watchlist items', (tester) async {
      final bloc = MockWatchlistTVsBloc();
      when(() => bloc.state)
          .thenReturn(const ListLoaded<TV>([testWatchlistTV]));
      await tester.pumpWidget(
        makeTestableWidget<WatchlistTVsBloc>(bloc, const WatchlistTVsPage()),
      );
      expect(find.byType(TVCard), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      verify(() => bloc.add(const FetchListRequested())).called(1);
    });

    testWidgets('should display empty message when watchlist is empty', (
      tester,
    ) async {
      final bloc = MockWatchlistTVsBloc();
      when(() => bloc.state).thenReturn(const ListLoaded<TV>(<TV>[]));
      await tester.pumpWidget(
        makeTestableWidget<WatchlistTVsBloc>(bloc, const WatchlistTVsPage()),
      );
      expect(find.byKey(const Key('empty_message')), findsOneWidget);
    });
  });

  group('SearchTVPage', () {
    late MockSearchTVsBloc bloc;

    setUpAll(() => registerFallbackValue(const SearchQuerySubmitted('')));
    setUp(() => bloc = MockSearchTVsBloc());

    testWidgets('should submit trimmed query to the bloc', (tester) async {
      when(() => bloc.state).thenReturn(const ListEmpty<TV>());
      await tester.pumpWidget(
        makeTestableWidget<SearchTVsBloc>(bloc, const SearchTVPage()),
      );
      await tester.enterText(
        find.byKey(const Key('search_tv_field')),
        '  breaking bad ',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      verify(() => bloc.add(const SearchQuerySubmitted('breaking bad')))
          .called(1);
    });

    testWidgets('should not search for an empty query', (tester) async {
      when(() => bloc.state).thenReturn(const ListEmpty<TV>());
      await tester.pumpWidget(
        makeTestableWidget<SearchTVsBloc>(bloc, const SearchTVPage()),
      );
      await tester.enterText(find.byKey(const Key('search_tv_field')), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('should display progress bar when loading', (tester) async {
      when(() => bloc.state).thenReturn(const ListLoading<TV>());
      await tester.pumpWidget(
        makeTestableWidget<SearchTVsBloc>(bloc, const SearchTVPage()),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display results when loaded', (tester) async {
      useSmallScreen(tester);
      when(() => bloc.state).thenReturn(const ListLoaded<TV>(testTVList));
      await tester.pumpWidget(
        makeTestableWidget<SearchTVsBloc>(bloc, const SearchTVPage()),
      );
      expect(find.byType(TVCard), findsOneWidget);
    });

    testWidgets('should display empty message when there is no result', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(const ListLoaded<TV>(<TV>[]));
      await tester.pumpWidget(
        makeTestableWidget<SearchTVsBloc>(bloc, const SearchTVPage()),
      );
      expect(find.byKey(const Key('empty_message')), findsOneWidget);
    });

    testWidgets('should display error message when Error', (tester) async {
      when(() => bloc.state)
          .thenReturn(const ListError<TV>('Failed to connect to the network'));
      await tester.pumpWidget(
        makeTestableWidget<SearchTVsBloc>(bloc, const SearchTVPage()),
      );
      expect(find.text('Failed to connect to the network'), findsOneWidget);
    });
  });
}
