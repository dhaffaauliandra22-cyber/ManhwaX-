import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class NetworkComicImage extends StatelessWidget {
  const NetworkComicImage({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.memCacheWidth,
    super.key,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final int? memCacheWidth;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return _placeholder();
    }
    return CachedNetworkImage(
      imageUrl: url!,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: memCacheWidth,
      httpHeaders: const {
        'User-Agent': 'MangaReader/1.0',
      },
      placeholder: (context, _) => _placeholder(),
      errorWidget: (context, _, dynamic error) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return ColoredBox(
      color: const Color(0x22111111),
      child: SizedBox(
        width: width,
        height: height,
        child: const Center(child: Icon(Icons.broken_image_outlined)),
      ),
    );
  }
}
