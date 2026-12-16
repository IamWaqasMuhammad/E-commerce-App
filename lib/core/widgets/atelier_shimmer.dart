import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Animated Light/Dark-aware shimmer surface for editorial skeleton loaders.
class AtelierShimmer extends StatefulWidget {
  const AtelierShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<AtelierShimmer> createState() => _AtelierShimmerState();
}

class _AtelierShimmerState extends State<AtelierShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final highlightColor = isDark
        ? AppColors.darkBorder
        : AppColors.lightBackground;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final slide = (_controller.value * 2) - 1;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 + slide, -0.2),
              end: Alignment(1.0 + slide, 0.2),
              colors: <Color>[baseColor, highlightColor, baseColor],
              stops: const <double>[0.1, 0.5, 0.9],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

/// Rounded skeleton block used inside [AtelierShimmer] layouts.
class AtelierShimmerBox extends StatelessWidget {
  const AtelierShimmerBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 12,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
