import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/widgets/atelier_product_card.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/product_details/controller/product_details_controller.dart';
import 'package:e_commerce_app/features/product_details/widgets/product_details_bottom_bar.dart';
import 'package:e_commerce_app/features/product_details/widgets/product_gallery_header.dart';
import 'package:e_commerce_app/features/product_details/widgets/product_variant_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Product Details screen with image gallery, colorway/size selectors, care notes, and related pieces.
class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({super.key});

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
    final warningColor = isDark
        ? AppColors.warningDark
        : AppColors.warningLight;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          switch (controller.viewState.value) {
            case ViewState.loading:
              return const SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: AtelierLoadingBlock(
                  label: 'LOADING GARMENT ARCHIVE...',
                  style: AtelierLoadingStyle.detail,
                ),
              );
            case ViewState.error:
              return Padding(
                padding: const EdgeInsets.all(20),
                child: AtelierStateCard(
                  icon: Icons.cloud_off_rounded,
                  title: 'Unable to Load Garment',
                  subtitle: 'We could not retrieve this piece right now.',
                  actionLabel: 'RETRY',
                  onAction: controller.retryLoad,
                  isError: true,
                ),
              );
            case ViewState.empty:
              return Padding(
                padding: const EdgeInsets.all(20),
                child: AtelierStateCard(
                  icon: Icons.checkroom_outlined,
                  title: 'Piece Not Found',
                  subtitle: 'This archival garment is no longer available.',
                  actionLabel: 'GO BACK',
                  onAction: () => Get.back<void>(),
                ),
              );
            case ViewState.data:
              final item = controller.product.value!;
              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => ProductGalleryHeader(
                        product: item,
                        images: controller.galleryImages.toList(),
                        pageController: controller.galleryController,
                        currentIndex: controller.currentImageIndex.value,
                        isWishlisted: controller.isProductWishlisted(item.id),
                        cartBadgeCount: controller.cartBadgeCount,
                        onPageChanged: controller.onGalleryPageChanged,
                        onBackTap: () => Get.back<void>(),
                        onWishlistTap: () => controller.toggleWishlist(item),
                        onBagTap: controller.openBag,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.genderCategory.toUpperCase()} · ${item.productType.toUpperCase()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.semiBold14.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 1.8,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: warningColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.rating.toStringAsFixed(1),
                                    style: AppTextStyles.semiBold14.copyWith(
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            style: AppTextStyles.bold24.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.subtitle.isNotEmpty
                                      ? item.subtitle
                                      : 'Aurelia Studio Capsule',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.regular14.copyWith(
                                    color: secondaryColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Obx(
                                () => Text(
                                  controller.formatPrice(item.price),
                                  style: AppTextStyles.bold24.copyWith(
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Obx(
                            () => ProductVariantSelector(
                              colors: controller.colorOptions.toList(),
                              sizes: item.sizes.isNotEmpty
                                  ? item.sizes
                                  : const <String>['One Size'],
                              selectedColor: controller.selectedColor.value,
                              selectedSize: controller.selectedSize.value,
                              quantity: controller.quantity.value,
                              onColorSelected: controller.selectColor,
                              onSizeSelected: controller.selectSize,
                              onIncrementQuantity: controller.incrementQuantity,
                              onDecrementQuantity: controller.decrementQuantity,
                              onSizeGuideTap: controller.openSizeGuide,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ATELIER NOTES',
                                  style: AppTextStyles.semiBold14.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 1.6,
                                    color: secondaryColor,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.description,
                                  style: AppTextStyles.regular14.copyWith(
                                    height: 1.55,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Divider(height: 1, color: borderColor),
                                const SizedBox(height: 12),
                                Text(
                                  'Complimentary courier delivery over \$350 · 30-day atelier returns · Cash on Delivery available.',
                                  style: AppTextStyles.regular12.copyWith(
                                    height: 1.45,
                                    color: secondaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (controller.relatedProducts.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              'CURATED PAIRINGS',
                              style: AppTextStyles.semiBold14.copyWith(
                                fontSize: 10,
                                letterSpacing: 1.8,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'You May Also Like',
                              style: AppTextStyles.bold20.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.relatedProducts.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.68,
                                  ),
                              itemBuilder: (context, index) {
                                final related =
                                    controller.relatedProducts[index];
                                return Obx(
                                  () => AtelierProductCard(
                                    product: related,
                                    isWishlisted: controller
                                        .isProductWishlisted(related.id),
                                    onTap: () => controller
                                        .selectRelatedProduct(related),
                                    onAddTap: () =>
                                        controller.addRelatedToBag(related),
                                    onWishlistTap: () =>
                                        controller.toggleWishlist(related),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
          }
        }),
      ),
      bottomNavigationBar: Obx(() {
        final item = controller.product.value;
        if (controller.viewState.value != ViewState.data || item == null) {
          return const SizedBox.shrink();
        }
        final total = item.price * controller.quantity.value;
        return ProductDetailsBottomBar(
          inStock: item.inStock,
          totalLabel: controller.formatPrice(total),
          onAddToBag: controller.addCurrentToBag,
          onBuyNow: controller.buyNow,
        );
      }),
    );
  }
}
