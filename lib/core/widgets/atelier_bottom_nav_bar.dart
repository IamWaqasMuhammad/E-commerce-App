import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shared floating editorial bottom navigation bar matching the 5-tab Aurelia Studio layout.
class AtelierBottomNavBar extends StatelessWidget {
  const AtelierBottomNavBar({
    super.key,
    required this.currentIndex,
    this.cartBadgeCount = 0,
    this.onTabSelected,
  });

  final int currentIndex;
  final int cartBadgeCount;
  final ValueChanged<int>? onTabSelected;

  static const List<_NavItemData> _items = <_NavItemData>[
    _NavItemData(
      labelKey: 'nav_home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavItemData(
      labelKey: 'nav_category',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
    ),
    _NavItemData(
      labelKey: 'nav_wishlist',
      icon: Icons.favorite_outline_rounded,
      activeIcon: Icons.favorite_rounded,
    ),
    _NavItemData(
      labelKey: 'nav_cart',
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
    ),
    _NavItemData(
      labelKey: 'nav_profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  /// Default route-switching behavior across the 5 main tabs.
  static void handleDefaultNavigation(int index, {required int currentIndex}) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Get.offNamed<void>(AppRoutes.home);
      case 1:
        Get.offNamed<void>(AppRoutes.categories);
      case 2:
        Get.offNamed<void>(AppRoutes.wishlist);
      case 3:
        Get.offNamed<void>(AppRoutes.cart);
      case 4:
        Get.offNamed<void>(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightBackground;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final inactiveColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final activePillBg = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight.withValues(alpha: 0.2);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        child: Material(
          color: backgroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.darkBackground.withValues(
                    alpha: isDark ? 0.35 : 0.06,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Obx(() {
              // Subscribe to active language so tab labels rebuild immediately on locale switch.
              AtelierStoreService.to.selectedLanguage.value;

              return Row(
                children: List<Widget>.generate(_items.length, (index) {
                  final item = _items[index];
                  final isSelected = index == currentIndex;
                  final itemColor = isSelected
                      ? colorScheme.primary
                      : inactiveColor;
                  final showCartBadge = index == 3 && cartBadgeCount > 0;

                  return Expanded(
                    child: InkWell(
                      onTap: () => onTabSelected != null
                          ? onTabSelected!(index)
                          : handleDefaultNavigation(
                              index,
                              currentIndex: currentIndex,
                            ),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: EdgeInsets.symmetric(
                                horizontal: isSelected ? 14 : 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? activePillBg
                                    : colorScheme.surface.withValues(alpha: 0),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    isSelected ? item.activeIcon : item.icon,
                                    size: isSelected ? 22 : 20,
                                    color: itemColor,
                                  ),
                                  if (showCartBadge)
                                    Positioned(
                                      right: -9,
                                      top: -5,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colorScheme.primary,
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
                                          border: Border.all(
                                            color: backgroundColor,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          cartBadgeCount > 9
                                              ? '9+'
                                              : '$cartBadgeCount',
                                          style: AppTextStyles.semiBold14
                                              .copyWith(
                                                fontSize: 9,
                                                height: 1.0,
                                                color: colorScheme.onPrimary,
                                              ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.labelKey.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.semiBold14.copyWith(
                                  fontSize: 9,
                                  letterSpacing: 0.9,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: itemColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.labelKey,
    required this.icon,
    required this.activeIcon,
  });

  final String labelKey;
  final IconData icon;
  final IconData activeIcon;
}
