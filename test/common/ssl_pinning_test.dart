import 'dart:io';

import 'package:ditonton/common/ssl_pinning.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/io_client.dart';

/// `flutter test` mengganti semua `HttpClient` dengan versi palsu yang selalu
/// membalas 400. Override ini mengembalikan `HttpClient` asli supaya
/// handshake TLS benar-benar terjadi.
class _RealHttpOverrides extends HttpOverrides {}

/// Asset bundle yang isi sertifikatnya bisa diatur sendiri.
class _FakeAssetBundle extends CachingAssetBundle {
  final List<int> bytes;

  _FakeAssetBundle(this.bytes);

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(bytes));
}

void main() {
  // Sertifikat self-signed khusus test, untuk server HTTPS lokal.
  final localhostCert = File('test/fixtures/ssl/localhost.crt');
  final localhostKey = File('test/fixtures/ssl/localhost.key');

  test('should pin the bundled TMDB root certificate', () async {
    final client = await createPinnedHttpClient();
    addTearDown(client.close);

    expect(client, isA<IOClient>());
  });

  test('should fail loudly when the pinned certificate is invalid', () async {
    final bundle = _FakeAssetBundle('not a certificate'.codeUnits);

    expect(
      createPinnedHttpClient(bundle: bundle),
      throwsA(isA<TlsException>()),
    );
  });

  group('against an HTTPS server with another certificate', () {
    late HttpServer server;
    late Uri url;

    setUp(() async {
      final serverContext = SecurityContext()
        ..useCertificateChainBytes(localhostCert.readAsBytesSync())
        ..usePrivateKeyBytes(localhostKey.readAsBytesSync());
      server = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        serverContext,
      );
      server.listen(
        (request) => request.response
          ..write('secret data')
          ..close(),
      );
      url = Uri.parse('https://localhost:${server.port}/');
    });

    tearDown(() => server.close(force: true));

    test('should reject the connection (e.g. a MITM proxy)', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final client = await createPinnedHttpClient();
        addTearDown(client.close);

        await expectLater(client.get(url), throwsA(isA<HandshakeException>()));
      }, _RealHttpOverrides());
    });

    test('should connect when that certificate is the pinned one', () async {
      // Kontrol: server lokal bisa dihubungi bila sertifikatnya yang di-pin,
      // jadi penolakan di test sebelumnya memang karena pinning.
      await HttpOverrides.runWithHttpOverrides(() async {
        final client = await createPinnedHttpClient(
          bundle: _FakeAssetBundle(localhostCert.readAsBytesSync()),
        );
        addTearDown(client.close);

        final response = await client.get(url);

        expect(response.statusCode, 200);
        expect(response.body, 'secret data');
      }, _RealHttpOverrides());
    });
  });
}
