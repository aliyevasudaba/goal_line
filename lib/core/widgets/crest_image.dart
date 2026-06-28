import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_colors.dart';

class CrestImage extends StatelessWidget {
  const CrestImage({
    required this.imageUrl,
    this.size = 34,
    super.key,
  });

  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    if (url == null || url.trim().isEmpty) {
      return _FallbackCrest(size: size);
    }

    final isSvg = url.toLowerCase().endsWith('.svg');

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: AppColors.border),
      ),
      child: isSvg
          ? SvgPicture.network(
              url,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => _LoadingCrest(size: size),
            )
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              placeholder: (_, _) => _LoadingCrest(size: size),
              errorWidget: (_, _, _) => _FallbackCrest(size: size),
            ),
    );
  }
}

class _FallbackCrest extends StatelessWidget {
  const _FallbackCrest({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(
        Icons.shield_rounded,
        color: AppColors.primaryGreen,
        size: size * 0.58,
      ),
    );
  }
}

class _LoadingCrest extends StatelessWidget {
  const _LoadingCrest({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size * 0.38,
        height: size * 0.38,
        child: const CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}