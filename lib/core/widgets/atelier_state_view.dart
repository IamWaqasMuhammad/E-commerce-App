import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/widgets/atelier_shimmer.dart';
import 'package:flutter/material.dart';

/// Skeleton layout variants for [AtelierLoadingBlock].
enum AtelierLoadingStyle { grid, list, detail }

/// Shared Loading, Empty, and Error states for data-fetching screens.
class AtelierStateCard extends StatelessWidget {
  const AtelierStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final badgeBackground = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight.withValues(alpha: 0.22);
    final iconColor = isError
        ? (isDark ? AppColors.errorDark : AppColors.errorLight)
        : theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: badgeBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 26, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.semiBold16.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              height: 1.45,
              color: secondaryColor,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: 210,
              child: ElevatedButton(
                onPressed: onAction,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(actionLabel!),
                ),
              ),
            ),
          ],
          if (secondaryActionLabel != null && onSecondaryAction != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: 210,
              child: OutlinedButton(
                onPressed: onSecondaryAction,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(secondaryActionLabel!),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Editorial shimmer skeleton block used while UI state transitions to loaded data.
class AtelierLoadingBlock extends StatelessWidget {
  const AtelierLoadingBlock({
    super.key,
    this.label = 'CURATING ATELIER PIECES...',
    this.style = AtelierLoadingStyle.grid,
  });

  final String label;
  final AtelierLoadingStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.medium12.copyWith(
                        fontSize: 10,
                        letterSpacing: 1.5,
                        color: secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          AtelierShimmer(child: _buildSkeleton()),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    switch (style) {
      case AtelierLoadingStyle.grid:
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (_, _) => const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AtelierShimmerBox(height: 150, borderRadius: 14)),
              SizedBox(height: 8),
              AtelierShimmerBox(width: 120, height: 14, borderRadius: 6),
              SizedBox(height: 6),
              AtelierShimmerBox(width: 72, height: 12, borderRadius: 6),
            ],
          ),
        );
      case AtelierLoadingStyle.list:
        return Column(
          children: List<Widget>.generate(
            3,
            (index) => Padding(
              padding: EdgeInsets.only(bottom: index == 2 ? 0 : 12),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AtelierShimmerBox(width: 88, height: 112, borderRadius: 14),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AtelierShimmerBox(
                          width: 90,
                          height: 12,
                          borderRadius: 6,
                        ),
                        SizedBox(height: 8),
                        AtelierShimmerBox(height: 16, borderRadius: 6),
                        SizedBox(height: 8),
                        AtelierShimmerBox(
                          width: 140,
                          height: 12,
                          borderRadius: 6,
                        ),
                        SizedBox(height: 16),
                        AtelierShimmerBox(
                          width: 110,
                          height: 30,
                          borderRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      case AtelierLoadingStyle.detail:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtelierShimmerBox(height: 260, borderRadius: 20),
            SizedBox(height: 18),
            AtelierShimmerBox(width: 120, height: 12, borderRadius: 6),
            SizedBox(height: 10),
            AtelierShimmerBox(width: 240, height: 22, borderRadius: 8),
            SizedBox(height: 16),
            AtelierShimmerBox(height: 120, borderRadius: 16),
          ],
        );
    }
  }
}
