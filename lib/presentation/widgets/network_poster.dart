import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton/common/constants.dart';
import 'package:material_ui/material_ui.dart';

/// Gambar dari TMDB dengan indikator loading dan ikon error yang seragam.
///
/// Kalau [path] `null` (data tidak punya gambar), yang tampil adalah kotak
/// abu-abu berisi [fallbackIcon].
class NetworkPoster extends StatelessWidget {
  final String? path;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final IconData fallbackIcon;
  final double? fallbackIconSize;

  const NetworkPoster(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit,
    this.fallbackIcon = Icons.tv,
    this.fallbackIconSize,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = path;
    if (imagePath == null) {
      return Container(
        width: width,
        height: height,
        color: kGrey,
        child: Icon(fallbackIcon, size: fallbackIconSize),
      );
    }
    return CachedNetworkImage(
      imageUrl: '$baseImageUrl$imagePath',
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    );
  }
}
