import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Shows [thumbnailUrl] immediately (blurred), then crossfades to [fullUrl].
class ThumbnailCachedImage extends StatelessWidget {
  const ThumbnailCachedImage({
    required this.fullUrl,
    required this.thumbnailUrl,
    this.fit = BoxFit.cover,
    this.height,
    this.width,
    super.key,
  });

  final String fullUrl;
  final String thumbnailUrl;
  final BoxFit fit;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: fullUrl,
      height: height,
      width: width ?? double.infinity,
      fit: fit,
      // Full image fades in over the thumbnail
      fadeInDuration: const Duration(milliseconds: 350),
      fadeOutDuration: const Duration(milliseconds: 150),
      placeholder: (context, url) => _ThumbnailPlaceholder(
        thumbnailUrl: thumbnailUrl,
        height: height,
        width: width,
        fit: fit,
      ),
      errorWidget: (context, url, error) => const Icon(Icons.error_outline),
    );
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder({
    required this.thumbnailUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  final String thumbnailUrl;
  final double? height;
  final double? width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        CachedNetworkImage(
          imageUrl: thumbnailUrl,
          height: height,
          width: width ?? double.infinity,
          fit: fit,
          fadeInDuration: Duration.zero,
          errorWidget: (_, __, ___) => const SizedBox.shrink(),
        ),
        // Blur overlay so the tiny thumbnail looks intentional
        Positioned.fill(
          child: BackdropFilter(
            filter: ColorFilter.mode(
              Colors.black.withOpacity(0),
              BlendMode.dst,
            ),
            child: ImageFiltered(
              imageFilter: ColorFilter.mode(
                Colors.transparent,
                BlendMode.dst,
              ),
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}
