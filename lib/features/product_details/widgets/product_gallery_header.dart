import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/widgets/atelier_product_image.dart';
import 'package:flutter/material.dart';

/// Swipeable garment photography header with floating navigation, bag badge, and wishlist actions.
class ProductGalleryHeader extends StatelessWidget {
  const ProductGalleryHeader({
    super.key,
    required this.product,
    required this.images,
    required this.pageController,
    required this.currentIndex,
    required this.isWishlisted,
    required this.cartBadgeCount,
    required this.onPageChanged,
    required this.onBackTap,
    required this.onWishlistTap,
    required this.onBagTap,
  });

  final ProductModel product;
  final List<String> images;
  final PageController pageController;
  final int currentIndex;
  final bool isWishlisted;
  final int cartBadgeCount;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onBackTap;
  final VoidCallback onWishlistTap;
  final VoidCallback onBagTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.scaffoldBackgroundColor.withValues(alpha: 0.9);
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return SizedBox(
      height: 360,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            child: PageView.builder(
              controller: pageController,
              itemCount: images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                return AtelierProductImage(
                  imageUrl: images[index],
                  placeholderIconSize: 48,
                );
              },
            ),
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _FloatingIconBtn(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  iconColor: colorScheme.onSurface,
                  onTap: onBackTap,
                ),
                Row(
                  children: [
                    _FloatingIconBtn(
                      icon: isWishlisted
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      tooltip: 'Toggle wishlist',
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      iconColor: isWishlisted
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                      onTap: onWishlistTap,
                    ),
                    const SizedBox(width: 10),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _FloatingIconBtn(
                          icon: Icons.shopping_bag_outlined,
                          tooltip: 'Open bag',
                          surfaceColor: surfaceColor,
                          borderColor: borderColor,
                          iconColor: colorScheme.onSurface,
                          onTap: onBagTap,
                        ),
                        if (cartBadgeCount > 0)
                          Positioned(
                            right: -2,
                            top: -2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                cartBadgeCount > 9 ? '9+' : '$cartBadgeCount',
                                style: AppTextStyles.semiBold14.copyWith(
                                  fontSize: 9,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 14,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (product.badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: borderColor),
                    ),
                    child: Text(
                      product.badge!,
                      style: AppTextStyles.semiBold14.copyWith(
                        fontSize: 10,
                        letterSpacing: 1.4,
                        color: colorScheme.primary,
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List<Widget>.generate(images.length, (index) {
                      final active = index == currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? colorScheme.primary
                              : colorScheme.onSurface.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingIconBtn extends StatelessWidget {
  const _FloatingIconBtn({
    required this.icon,
    required this.tooltip,
    required this.surfaceColor,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color surfaceColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: surfaceColor,
        shape: CircleBorder(side: BorderSide(color: borderColor)),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}
