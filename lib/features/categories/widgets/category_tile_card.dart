import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Editorial department tile card matching HTML CategoryTile (`01 · EDITION`).
class CategoryTileCard extends StatelessWidget {
  const CategoryTileCard({
    super.key,
    required this.department,
    required this.onTap,
  });

  final CategoryDepartment department;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scrimBase = isDark
        ? AppColors.darkBackground
        : AppColors.lightTextPrimary;
    final onCardText = AppColors.lightBackground;

    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              department.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: AppColors.primaryDark),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scrimBase.withValues(alpha: 0.15),
                    scrimBase.withValues(alpha: 0.84),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    department.editionCode,
                    style: AppTextStyles.medium12.copyWith(
                      fontSize: 9,
                      letterSpacing: 1.5,
                      color: onCardText.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    department.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.semiBold18.copyWith(color: onCardText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    department.itemCountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.medium12.copyWith(
                      fontSize: 9,
                      letterSpacing: 1.2,
                      color: onCardText.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
