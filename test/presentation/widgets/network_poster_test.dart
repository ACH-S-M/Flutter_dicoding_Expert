import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/presentation/widgets/network_poster.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget makeTestableWidget(Widget body) => MaterialApp(home: body);

  testWidgets('should load the image from TMDB with the given size', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget(
        const NetworkPoster('/poster.jpg', width: 80, fit: BoxFit.cover),
      ),
    );

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.imageUrl, '$baseImageUrl/poster.jpg');
    expect(image.width, 80);
    expect(image.fit, BoxFit.cover);
  });

  testWidgets('should show a spinner while loading and an icon on error', (
    tester,
  ) async {
    await tester.pumpWidget(makeTestableWidget(const NetworkPoster('/a.jpg')));

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    final context = tester.element(find.byType(NetworkPoster));
    final placeholder = image.placeholder!(context, image.imageUrl);
    final error = image.errorWidget!(context, image.imageUrl, Exception());

    expect((placeholder as Center).child, isA<CircularProgressIndicator>());
    expect((error as Icon).icon, Icons.error);
  });

  testWidgets(
    'should show a grey box with the default icon when path is null',
    (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(const NetworkPoster(null, width: 110)),
      );

      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(find.byIcon(Icons.tv), findsOneWidget);
      final box = tester.widget<Container>(find.byType(Container));
      expect(box.color, kGrey);
    },
  );

  testWidgets('should use the custom fallback icon and size', (tester) async {
    await tester.pumpWidget(
      makeTestableWidget(
        const NetworkPoster(
          null,
          fallbackIcon: Icons.movie_outlined,
          fallbackIconSize: 40,
        ),
      ),
    );

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, Icons.movie_outlined);
    expect(icon.size, 40);
  });
}
