import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/common/utils.dart';
import 'package:ditonton/domain/entities/episode.dart';
import 'package:ditonton/domain/entities/season.dart';
import 'package:ditonton/domain/entities/season_detail.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/domain/entities/tv_detail.dart';
import 'package:ditonton/presentation/bloc/list/fetch_list_bloc.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/mock_blocs.dart';
import '../../helpers/navigation_helper.dart';

/// Navigasi dan state yang jarang muncul di halaman-halaman TV series.
void main() {
  group('HomeTvPage navigation', () {
    late MockOnTheAirTvsBloc onTheAirBloc;
    late MockPopularTvsBloc popularBloc;
    late MockTopRatedTvsBloc topRatedBloc;

    setUp(() {
      onTheAirBloc = MockOnTheAirTvsBloc();
      popularBloc = MockPopularTvsBloc();
      topRatedBloc = MockTopRatedTvsBloc();
      const loaded = ListLoaded<Tv>(testTvList);
      when(() => onTheAirBloc.state).thenReturn(loaded);
      when(() => popularBloc.state).thenReturn(loaded);
      when(() => topRatedBloc.state).thenReturn(loaded);
    });

    Future<void> pumpHome(WidgetTester tester) {
      return tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<OnTheAirTvsBloc>.value(value: onTheAirBloc),
            BlocProvider<PopularTvsBloc>.value(value: popularBloc),
            BlocProvider<TopRatedTvsBloc>.value(value: topRatedBloc),
          ],
          child: const MaterialApp(
            home: HomeTvPage(),
            onGenerateRoute: stubRoute,
          ),
        ),
      );
    }

    testWidgets('search button should open the tv search page', (tester) async {
      await pumpHome(tester);

      await tester.tap(find.byKey(const Key('search_tv_button')));
      await pumpRouteTransition(tester);

      expect(findRoute(SearchTvPage.routeName), findsOneWidget);
    });

    testWidgets('See More should open each category page', (tester) async {
      await pumpHome(tester);
      final routes = [
        OnTheAirTvsPage.routeName,
        PopularTvsPage.routeName,
        TopRatedTvsPage.routeName,
      ];

      for (var i = 0; i < routes.length; i++) {
        final seeMore = find.text('See More').at(i);
        await tester.ensureVisible(seeMore);
        await tester.tap(seeMore);
        await pumpRouteTransition(tester);
        expect(findRoute(routes[i]), findsOneWidget);

        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await pumpRouteTransition(tester);
      }
    });

    testWidgets('tapping a poster should open the tv detail', (tester) async {
      await pumpHome(tester);

      await tester.tap(
        find
            .descendant(
              of: find.byType(TvList).first,
              matching: find.byType(InkWell),
            )
            .first,
      );
      await pumpRouteTransition(tester);

      expect(findRoute(TvDetailPage.routeName, testTv.id), findsOneWidget);
    });
  });

  group('TvDetailPage', () {
    late MockTvDetailBloc bloc;

    setUp(() => bloc = MockTvDetailBloc());

    TvDetail tvDetail({List<Season> seasons = const [testSeason]}) => TvDetail(
      id: testTvDetail.id,
      name: testTvDetail.name,
      originalName: testTvDetail.originalName,
      overview: testTvDetail.overview,
      posterPath: testTvDetail.posterPath,
      backdropPath: testTvDetail.backdropPath,
      genres: testTvDetail.genres,
      firstAirDate: testTvDetail.firstAirDate,
      lastAirDate: testTvDetail.lastAirDate,
      status: testTvDetail.status,
      numberOfSeasons: seasons.length,
      numberOfEpisodes: testTvDetail.numberOfEpisodes,
      episodeRunTime: testTvDetail.episodeRunTime,
      voteAverage: testTvDetail.voteAverage,
      voteCount: testTvDetail.voteCount,
      seasons: seasons,
    );

    void arrange({
      TvDetail? tv,
      RequestState recommendationState = RequestState.loaded,
      String message = '',
    }) {
      when(() => bloc.state).thenReturn(
        TvDetailState(
          tvState: RequestState.loaded,
          tv: tv ?? tvDetail(),
          recommendationState: recommendationState,
          recommendations: testTvList,
          message: message,
        ),
      );
    }

    /// Membuka detail di atas halaman '/' agar tombol kembali bisa diuji.
    Future<void> pumpDetail(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider<TvDetailBloc>.value(
          value: bloc,
          child: MaterialApp(
            initialRoute: TvDetailPage.routeName,
            onGenerateRoute: (settings) =>
                settings.name == TvDetailPage.routeName
                ? MaterialPageRoute(
                    builder: (_) =>
                        TvDetailPage(id: settings.arguments as int? ?? 1),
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

    Finder recommendationList() => inSheet(
      find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.key != const Key('season_list'),
      ),
    );

    testWidgets('should show nothing before the detail is requested', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(const TvDetailState());
      await pumpDetail(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('error_message')), findsNothing);
      expect(find.byType(TvDetailContent), findsNothing);
    });

    testWidgets('should show a spinner while recommendations load', (
      tester,
    ) async {
      arrange(
        tv: tvDetail(seasons: const []),
        recommendationState: RequestState.loading,
      );
      await pumpDetail(tester);

      expect(inSheet(find.byType(CircularProgressIndicator)), findsOneWidget);
    });

    testWidgets('should show the message when recommendations fail', (
      tester,
    ) async {
      arrange(
        recommendationState: RequestState.error,
        message: 'Failed to load recommendations',
      );
      await pumpDetail(tester);

      expect(find.text('Failed to load recommendations'), findsOneWidget);
    });

    testWidgets('should show nothing before recommendations are requested', (
      tester,
    ) async {
      arrange(recommendationState: RequestState.empty);
      await pumpDetail(tester);

      expect(recommendationList(), findsNothing);
    });

    testWidgets('should show a message when there are no seasons', (
      tester,
    ) async {
      arrange(tv: tvDetail(seasons: const []));
      await pumpDetail(tester);

      expect(find.text('No season information yet.'), findsOneWidget);
      expect(find.byType(SeasonCard), findsNothing);
    });

    testWidgets('should list every season, with a fallback for no poster', (
      tester,
    ) async {
      const specials = Season(
        id: 2,
        name: 'Specials',
        overview: '',
        posterPath: null,
        airDate: null,
        seasonNumber: 0,
        episodeCount: 3,
      );
      arrange(tv: tvDetail(seasons: const [testSeason, specials]));
      await pumpDetail(tester);

      expect(find.byType(SeasonCard), findsNWidgets(2));
      expect(find.text('Specials'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SeasonCard).last,
          matching: find.byIcon(Icons.tv),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tapping a recommendation should load that tv series', (
      tester,
    ) async {
      arrange();
      await pumpDetail(tester);
      final recommendation = find
          .descendant(of: recommendationList(), matching: find.byType(InkWell))
          .first;

      await tester.ensureVisible(recommendation);
      clearInteractions(bloc);
      await tester.tap(recommendation);
      await pumpRouteTransition(tester);

      verify(() => bloc.add(FetchTvDetail(testTv.id))).called(1);
    });

    testWidgets('back button should close the detail page', (tester) async {
      arrange();
      await pumpDetail(tester);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await pumpRouteTransition(tester);

      expect(find.byType(TvDetailPage), findsNothing);
      expect(findRoute('/'), findsOneWidget);
    });
  });

  group('TvSeasonDetailPage', () {
    late MockTvSeasonDetailBloc bloc;
    const args = TvSeasonDetailArgs(tvId: 1, seasonNumber: 0, tvName: 'Name');

    setUp(() => bloc = MockTvSeasonDetailBloc());

    Future<void> pumpSeason(WidgetTester tester) {
      return tester.pumpWidget(
        BlocProvider<TvSeasonDetailBloc>.value(
          value: bloc,
          child: const MaterialApp(home: TvSeasonDetailPage(args: args)),
        ),
      );
    }

    testWidgets('should request the season and show nothing until then', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(const TvSeasonDetailEmpty());
      await pumpSeason(tester);

      verify(
        () => bloc.add(const FetchTvSeasonDetail(tvId: 1, seasonNumber: 0)),
      ).called(1);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('error_message')), findsNothing);
    });

    testWidgets('should show fallback images when season has no pictures', (
      tester,
    ) async {
      const episode = Episode(
        id: 1,
        name: 'Behind the Scenes',
        overview: '',
        stillPath: null,
        airDate: null,
        episodeNumber: 1,
        seasonNumber: 0,
        runtime: null,
        voteAverage: 0,
      );
      when(() => bloc.state).thenReturn(
        const TvSeasonDetailLoaded(
          SeasonDetail(
            id: 2,
            name: 'Specials',
            overview: '',
            posterPath: null,
            airDate: null,
            seasonNumber: 0,
            episodes: [episode],
          ),
        ),
      );
      await pumpSeason(tester);

      expect(find.byIcon(Icons.tv), findsOneWidget);
      expect(find.byIcon(Icons.movie_outlined), findsOneWidget);
      expect(find.text('Behind the Scenes'), findsOneWidget);
    });
  });

  testWidgets('WatchlistTvsPage should reload when coming back to it', (
    tester,
  ) async {
    final bloc = MockWatchlistTvsBloc();
    when(() => bloc.state).thenReturn(const ListLoaded<Tv>([testWatchlistTv]));
    await tester.pumpWidget(
      BlocProvider<WatchlistTvsBloc>.value(
        value: bloc,
        child: MaterialApp(
          home: const WatchlistTvsPage(),
          navigatorObservers: [routeObserver],
          onGenerateRoute: stubRoute,
        ),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.pushNamed(TvDetailPage.routeName, arguments: 1);
    await pumpRouteTransition(tester);
    navigator.pop();
    await pumpRouteTransition(tester);

    verify(() => bloc.add(const FetchListRequested())).called(2);
  });
}
