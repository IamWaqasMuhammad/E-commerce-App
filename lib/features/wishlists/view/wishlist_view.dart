import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_bottom_nav_bar.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/wishlists/controller/wishlist_controller.dart';
import 'package:e_commerce_app/features/wishlists/widgets/wishlist_item_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Saved Wishlist screen with filter chips, Move-to-Bag actions, and 4-state UI.
class WishlistView extends GetView<WishlistController> {
  const WishlistView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: controller.refreshWishlist,
          color: colorScheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtelierAppHeader(
                  showBackButton: true,
                  onBackTap: () => Get.offNamed<void>(AppRoutes.home),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'CURATED ARCHIVE · SAVED PIECES',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiBold14.copyWith(
                          fontSize: 10,
                          letterSpacing: 1.8,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          '${controller.savedItems.length} Saved',
                          style: AppTextStyles.medium12.copyWith(
                            fontSize: 10,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'wishlist_title'.tr,
                  style: AppTextStyles.bold24.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'wishlist_subtitle'.tr,
                  style: AppTextStyles.regular14.copyWith(
                    height: 1.45,
                    color: secondaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                _WishlistFilterRow(controller: controller),
                const SizedBox(height: 16),
                Obx(() => _buildBody(context)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => AtelierBottomNavBar(
          currentIndex: 2,
          cartBadgeCount: controller.cartBadgeCount,
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    AtelierStoreService.to.selectedLanguage.value;
    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(
          label: 'LOADING SAVED PIECES...',
          style: AtelierLoadingStyle.list,
        );
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Wishlist',
          subtitle: 'Could not load your saved pieces right now.',
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.favorite_border_rounded,
          title: 'wishlist_empty_title'.tr,
          subtitle:
              'Save coats, knitwear, and leathergoods you love while browsing the atelier.',
          actionLabel: 'explore_archive'.tr,
          onAction: controller.exploreCollection,
        );
      case ViewState.data:
        final items = controller.filteredItems;
        if (items.isEmpty) {
          return AtelierStateCard(
            icon: Icons.filter_alt_off_outlined,
            title: 'No Saved Pieces in This Edit',
            subtitle:
                'None of your saved pieces match the selected category filter.',
            actionLabel: 'SHOW ALL',
            onAction: controller.resetFilter,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _WishlistActionStrip(
              itemCount: items.length,
              onMoveAllToBag: controller.moveAllToBag,
              onClearAll: controller.clearWishlist,
            ),
            const SizedBox(height: 14),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final product = items[index];
                return WishlistItemCard(
                  product: product,
                  onTap: () => controller.openProductDetails(product),
                  onMoveToBag: () => controller.moveToBag(product),
                  onRemove: () => controller.removeItem(product),
                );
              },
            ),
          ],
        );
    }
  }
}

class _WishlistFilterRow extends StatelessWidget {
  const _WishlistFilterRow({required this.controller});

  final WishlistController controller;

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

    return SizedBox(
      height: 40,
      child: Obx(() {
        final chips = controller.filterChips;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: chips.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final filter = chips[index];
            return Obx(() {
              final isSelected = controller.selectedFilter.value == filter;
              return ChoiceChip(
                label: Text(
                  filter,
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.9,
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : secondaryColor,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => controller.selectFilter(filter),
                showCheckmark: false,
                selectedColor: theme.colorScheme.primary,
                backgroundColor: surfaceColor,
                side: BorderSide(
                  color: isSelected ? theme.colorScheme.primary : borderColor,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              );
            });
          },
        );
      }),
    );
  }
}

class _WishlistActionStrip extends StatelessWidget {
  const _WishlistActionStrip({
    required this.itemCount,
    required this.onMoveAllToBag,
    required this.onClearAll,
  });

  final int itemCount;
  final VoidCallback onMoveAllToBag;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onMoveAllToBag,
              child: Row(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'MOVE ALL ($itemCount) TO BAG',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiBold14.copyWith(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: onClearAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'clear_all'.tr,
              style: AppTextStyles.semiBold14.copyWith(
                fontSize: 11,
                letterSpacing: 0.8,
                color: errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
