import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_bottom_nav_bar.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/cart/controller/cart_controller.dart';
import 'package:e_commerce_app/features/cart/widgets/cart_item_card.dart';
import 'package:e_commerce_app/features/cart/widgets/cart_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shopping Bag screen with quantity steppers, promo codes, shipping progress, and 4-state UI.
class CartView extends GetView<CartController> {
  const CartView({super.key});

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
          onRefresh: controller.refreshCart,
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
                        'SHOPPING BAG · EDITION 04',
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
                          '${controller.totalQuantity} Items',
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
                  'cart_title'.tr,
                  style: AppTextStyles.bold24.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'cart_subtitle'.tr,
                  style: AppTextStyles.regular14.copyWith(
                    height: 1.45,
                    color: secondaryColor,
                  ),
                ),
                const SizedBox(height: 18),
                Obx(() => _buildBody(context)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => AtelierBottomNavBar(
          currentIndex: 3,
          cartBadgeCount: controller.totalQuantity,
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    AtelierStoreService.to.selectedLanguage.value;
    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(
          label: 'PREPARING SHOPPING BAG...',
          style: AtelierLoadingStyle.list,
        );
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Bag',
          subtitle: 'We could not load your shopping bag right now.',
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.shopping_bag_outlined,
          title: 'cart_empty_title'.tr,
          subtitle:
              'Explore our seasonal archive to add signature coats, knitwear, and leathergoods.',
          actionLabel: 'discover_pieces'.tr,
          onAction: controller.exploreCollection,
        );
      case ViewState.data:
        final cartItems = controller.items;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FreeShippingBanner(controller: controller),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cartItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return CartItemCard(
                  item: item,
                  onTap: () => controller.openProductDetails(item.product),
                  onIncrement: () => controller.incrementQuantity(item),
                  onDecrement: () => controller.decrementQuantity(item),
                  onRemove: () => controller.removeItem(item),
                  onSaveForLater: () => controller.saveForLater(item),
                  onSizeSelected: (size) =>
                      controller.updateItemSize(item, size),
                );
              },
            ),
            const SizedBox(height: 20),
            CartSummaryCard(controller: controller),
          ],
        );
    }
  }
}

class _FreeShippingBanner extends StatelessWidget {
  const _FreeShippingBanner({required this.controller});

  final CartController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final successColor = isDark
        ? AppColors.successDark
        : AppColors.successLight;

    return Obx(() {
      final remaining = controller.remainingForFreeShipping;
      final unlocked = remaining <= 0;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  unlocked
                      ? Icons.verified_outlined
                      : Icons.local_shipping_outlined,
                  size: 18,
                  color: unlocked ? successColor : colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    unlocked
                        ? 'Complimentary express atelier shipping unlocked.'
                        : 'Add \$${remaining.toStringAsFixed(0)} more for complimentary express shipping.',
                    style: AppTextStyles.medium12.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: controller.freeShippingProgress,
                minHeight: 5,
                backgroundColor: borderColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  unlocked ? successColor : colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
