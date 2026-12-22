import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/features/search/controller/search_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Removable recent search history list and popular trends chips.
class SearchHistoryAndTrends extends StatelessWidget {
  const SearchHistoryAndTrends({super.key, required this.controller});

  final ProductSearchController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'RECENT SEARCHES',
              style: AppTextStyles.semiBold14.copyWith(
                fontSize: 10,
                letterSpacing: 1.8,
                color: secondaryColor,
              ),
            ),
            Obx(
              () => controller.recentSearches.isNotEmpty
                  ? TextButton(
                      onPressed: controller.clearAllRecentSearches,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Clear all',
                        style: AppTextStyles.medium12.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(() {
          if (controller.recentSearches.isEmpty) {
            return Text(
              'No recent searches.',
              style: AppTextStyles.regular14.copyWith(color: secondaryColor),
            );
          }

          return Column(
            children: controller.recentSearches.map((term) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: surfaceColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: borderColor),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      Icons.history_rounded,
                      size: 18,
                      color: secondaryColor,
                    ),
                    title: Text(
                      term,
                      style: AppTextStyles.regular14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () => controller.removeRecentSearch(term),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: secondaryColor,
                      ),
                    ),
                    onTap: () => controller.applyQuery(term),
                  ),
                ),
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 18),
        Text(
          'POPULAR TRENDS',
          style: AppTextStyles.semiBold14.copyWith(
            fontSize: 10,
            letterSpacing: 1.8,
            color: secondaryColor,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CatalogConstants.popularTrends.map((trend) {
            return ActionChip(
              label: Text(
                trend,
                style: AppTextStyles.medium12.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              backgroundColor: surfaceColor,
              side: BorderSide(color: borderColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
              onPressed: () => controller.applyQuery(trend),
            );
          }).toList(),
        ),
      ],
    );
  }
}
