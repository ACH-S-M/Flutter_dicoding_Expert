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
      // Pakai IP langsung, bukan `localhost`: di sebagian mesin `localhost`
      // lebih dulu mengarah ke IPv6 (::1), sedangkan server hanya di IPv4.
      url = Uri.parse(
        'https://${InternetAddress.loopbackIPv4.address}:${server.port}/',
      );
    });

    tearDown(() => server.close(force: true));

    test('should reject the connection (e.g. a MITM proxy)', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final client = await createPinnedHttpClient();
        addTearDown(client.close);

        await expectLater(client.get(url), throwsA(isA<HandshakeException>()));
      }, _RealHttpOverrides());
    });

    test('should be reachable when certificate checks are skipped', () async {
      // Kontrol: server lokal bisa dihubungi oleh client yang menerima
      // sertifikat apa pun, jadi penolakan di test sebelumnya memang karena
      // sertifikatnya tidak lolos pinning, bukan karena server tidak jalan.
      //
      // Sengaja tidak memakai sertifikat localhost sebagai sertifikat yang
      // di-pin: di macOS/iOS verifikasi TLS dilakukan oleh sistem (Apple
      // SecTrust), yang menolak sertifikat self-signed seperti ini walaupun
      // sudah dipercaya, sehingga test itu hanya lolos di Windows/Linux.
      await HttpOverrides.runWithHttpOverrides(() async {
        final client = IOClient(
          HttpClient()..badCertificateCallback = (_, _, _) => true,
        );
        addTearDown(client.close);

        final response = await client.get(url);

        expect(response.statusCode, 200);
        expect(response.body, 'secret data');
      }, _RealHttpOverrides());
    });
  });
}
