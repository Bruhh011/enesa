import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/utils/cloudinary_url.dart';
import 'skeleton_box.dart';

class PosterImage extends StatelessWidget {
  const PosterImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.requestWidth = 600,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? width;
  final double? height;
  final int requestWidth;
  final BorderRadius borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: url.isEmpty
            ? const _Fallback()
            : CachedNetworkImage(
                imageUrl: CloudinaryUrl.optimize(url, width: requestWidth),
                fit: fit,
                placeholder: (_, __) => const SkeletonBox(radius: 0),
                errorWidget: (_, __, ___) => const _Fallback(),
              ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFE3E8F2),
      child: Center(
        child:
            Icon(Icons.image_not_supported_outlined, color: Color(0xFF9CA3AF)),
      ),
    );
  }
}
