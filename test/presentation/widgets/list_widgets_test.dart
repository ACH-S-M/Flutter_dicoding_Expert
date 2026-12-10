import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/tv.dart';
import 'package:ditonton/presentation/bloc/list/list_state.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_detail_page.dart';
import 'package:ditonton/presentation/widgets/movie_card_list.dart';
import 'package:ditonton/presentation/widgets/movie_list_view.dart';
import 'package:ditonton/presentation/widgets/tv_card_list.dart';
import 'package:ditonton/presentation/widgets/tv_list_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../dummy_data/dummy_tv_objects.dart';
import '../../helpers/navigation_helper.dart';

void main() {
  Widget makeTestableWidget(Widget body) => MaterialApp(
    home: Scaffold(body: body),
    onGenerateRoute: stubRoute,
  );

  group('MovieCard', () {
    testWidgets('should show title and overview', (tester) async {
      await tester.pumpWidget(makeTestableWidget(MovieCard(testMovie)));

      expect(find.text(testMovie.title!), findsOneWidget);
      expect(find.text(testMovie.overview!), findsOneWidget);
    });

    testWidgets('should show a dash when title and overview are missing', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const MovieCard(
            Movie.watchlist(
              id: 2,
              overview: null,
              posterPath: null,
              title: null,
            ),
          ),
        ),
      );

      expect(find.text('-'), findsNWidgets(2));
    });

    testWidgets('should open movie detail when tapped', (tester) async {
      await tester.pumpWidget(makeTestableWidget(MovieCard(testMovie)));

      await tester.tap(find.byType(InkWell));
      await pumpRouteTransition(tester);

      expect(
        findRoute(MovieDetailPage.routeName, testMovie.id),
        findsOneWidget,
      );
    });
  });

  group('TVCard', () {
    testWidgets('should show a dash when name and overview are missing', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const TVCard(
            TV.watchlist(id: 2, name: null, posterPath: null, overview: null),
          ),
        ),
      );

      expect(find.text('-'), findsNWidgets(2));
    });

    testWidgets('should open tv detail when tapped', (tester) async {
      await tester.pumpWidget(makeTestableWidget(const TVCard(testTV)));

      await tester.tap(find.byType(InkWell));
      await pumpRouteTransition(tester);

      expect(findRoute(TVDetailPage.routeName, testTV.id), findsOneWidget);
    });
  });

  group('list views', () {
    testWidgets('MovieListView should show nothing before data is requested', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(const MovieListView(state: ListEmpty<Movie>())),
      );

      expect(find.byType(ListView), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('error_message')), findsNothing);
    });

    testWidgets('TVListView should show nothing before data is requested', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(const TVListView(state: ListEmpty<TV>())),
      );

      expect(find.byType(ListView), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('error_message')), findsNothing);
    });
  });
}
