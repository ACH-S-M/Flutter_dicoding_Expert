import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Satu-satunya sertifikat yang dipercaya untuk koneksi ke TMDB.
///
/// Yang di-pin adalah root CA penerbit sertifikat `api.themoviedb.org`
/// (Amazon Root CA 1, berlaku sampai 2038), bukan sertifikat server
/// `*.themoviedb.org` yang diganti setiap tahun. Jadi aplikasi tidak putus
/// saat TMDB memperbarui sertifikatnya, tetapi server dengan sertifikat dari
/// CA lain (misalnya proxy yang menyadap lalu lintas) tetap ditolak.
const pinnedCertificateAsset = 'certificates/amazon_root_ca_1.pem';

/// Membuat HTTP client yang hanya mempercayai [pinnedCertificateAsset],
/// bukan daftar CA bawaan sistem.
///
/// Koneksi ke server yang sertifikatnya tidak diterbitkan CA tersebut gagal
/// dengan `HandshakeException` (turunan `TlsException`).
///
/// Di web TLS diurus oleh browser sehingga pinning tidak bisa dilakukan; di
/// sana dipakai client biasa.
Future<http.Client> createPinnedHttpClient({AssetBundle? bundle}) async {
  if (kIsWeb) return http.Client();

  final certificate = await (bundle ?? rootBundle).load(pinnedCertificateAsset);
  final context = SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificatesBytes(
      certificate.buffer.asUint8List(
        certificate.offsetInBytes,
        certificate.lengthInBytes,
      ),
    );
  final client = HttpClient(context: context)
    // Sertifikat yang gagal diverifikasi selalu ditolak, tanpa pengecualian.
    ..badCertificateCallback = (_, _, _) => false;
  return IOClient(client);
}
