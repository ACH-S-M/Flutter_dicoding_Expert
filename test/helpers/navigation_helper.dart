import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Route tiruan untuk widget test: menampilkan nama route dan argumennya,
/// sehingga test bisa memastikan navigasi menuju halaman yang benar tanpa
/// harus membangun halaman tujuan beserta BLoC-nya.
Route<dynamic> stubRoute(RouteSettings settings) {
  return MaterialPageRoute(
    settings: settings,
    builder: (_) =>
        Scaffold(body: Text(routeLabel(settings.name, settings.arguments))),
  );
}

String routeLabel(String? name, [Object? arguments]) =>
    arguments == null ? 'route:$name' : 'route:$name/$arguments';

/// Finder untuk halaman tiruan dari [stubRoute].
Finder findRoute(String name, [Object? arguments]) =>
    find.text(routeLabel(name, arguments));

/// Menunggu transisi halaman selesai. `pumpAndSettle` tidak bisa dipakai
/// karena indikator loading gambar beranimasi terus.
Future<void> pumpRouteTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}
