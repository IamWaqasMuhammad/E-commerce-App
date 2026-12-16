import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Renders either remote `http(s)` product URLs or local `assets/...` images seamlessly.
class AtelierProductImage extends StatelessWidget {
  const AtelierProductImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.placeholderIconSize = 30,
  });

  final String imageUrl;
  final BoxFit fit;
  final double placeholderIconSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeBg = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight.withValues(alpha: 0.22);
    final badgeFg = isDark
        ? AppColors.darkPrimaryAccent
        : AppColors.primaryDark;

    final isNetwork =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        imageUrl,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: badgeBg,
            alignment: Alignment.center,
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: badgeFg),
            ),
          );
        },
        errorBuilder: (_, _, _) => _fallbackPlaceholder(badgeBg, badgeFg),
      );
    }

    return Image.asset(
      imageUrl,
      fit: fit,
      errorBuilder: (_, _, _) => _fallbackPlaceholder(badgeBg, badgeFg),
    );
  }

  Widget _fallbackPlaceholder(Color bg, Color fg) {
    return Container(
      color: bg,
      alignment: Alignment.center,
      child: Icon(
        Icons.checkroom_outlined,
        size: placeholderIconSize,
        color: fg,
      ),
    );
  }
}
