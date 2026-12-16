import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_bottom_nav_bar.dart';
import 'package:e_commerce_app/core/widgets/atelier_product_card.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/home/controller/home_controller.dart';
import 'package:e_commerce_app/features/home/widgets/home_editorial_quote.dart';
import 'package:e_commerce_app/features/home/widgets/home_hero_banner.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Main Home editorial storefront view supporting 4 UI states & Light/Dark mode.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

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
          onRefresh: controller.refreshFeed,
          color: colorScheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AtelierAppHeader(),
                const SizedBox(height: 18),
                Text(
                  'AUTUMN / WINTER 2025 • PARIS STUDIO',
                  style: AppTextStyles.medium12.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.8,
                    color: secondaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Obx(
                  () => RichText(
                    text: TextSpan(
                      style: AppTextStyles.bold24.copyWith(
                        color: colorScheme.onSurface,
                      ),
                      children: [
                        TextSpan(text: 'good_morning'.tr),
                        TextSpan(
                          text: controller.greetingName,
                          style: AppTextStyles.bold24.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _SearchBarTrigger(
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  secondaryColor: secondaryColor,
                  onTap: controller.openSearch,
                ),
                const SizedBox(height: 16),
                HomeHeroBanner(onShopCollection: controller.openCategories),
                const SizedBox(height: 16),
                _HomeCategoryChips(controller: controller),
                const SizedBox(height: 20),
                Obx(() => _buildFeedBody(context)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => AtelierBottomNavBar(
          currentIndex: 0,
          cartBadgeCount: controller.cartCount.value,
        ),
      ),
    );
  }

  Widget _buildFeedBody(BuildContext context) {
    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(label: 'CURATING SEASONAL ARCHIVE...');
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Collection',
          subtitle: controller.errorMessage.value,
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.checkroom_outlined,
          title: 'No Pieces Available',
          subtitle: 'Check back soon for our upcoming seasonal capsule drop.',
          actionLabel: 'REFRESH',
          onAction: controller.retryLoad,
        );
      case ViewState.data:
        final arrivals = controller.newArrivals;
        final trending = controller.trendingProducts;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              eyebrow: 'JUST UNPACKED',
              title: 'new_arrivals'.tr,
              actionLabel: 'VIEW ALL ›',
              onAction: controller.openCategories,
            ),
            const SizedBox(height: 12),
            if (arrivals.isEmpty)
              AtelierStateCard(
                icon: Icons.filter_alt_off_outlined,
                title: 'No Matches in This Edit',
                subtitle:
                    'No new arrivals matched the selected filter. Show all pieces instead.',
                actionLabel: 'SHOW ALL',
                onAction: controller.resetChipFilter,
              )
            else
              _ProductGrid(products: arrivals, controller: controller),
            const SizedBox(height: 20),
            const HomeEditorialQuote(),
            const SizedBox(height: 22),
            _SectionHeader(
              eyebrow: 'CURATED DEMAND',
              title: 'trending_now'.tr,
              actionLabel: 'EXPLORE ›',
              onAction: controller.openSearch,
            ),
            const SizedBox(height: 12),
            _ProductGrid(products: trending, controller: controller),
            const SizedBox(height: 20),
            HomeFittingServiceCard(onTap: controller.bookFittingConsultation),
          ],
        );
    }
  }
}

class _SearchBarTrigger extends StatelessWidget {
  const _SearchBarTrigger({
    required this.surfaceColor,
    required this.borderColor,
    required this.secondaryColor,
    required this.onTap,
  });

  final Color surfaceColor;
  final Color borderColor;
  final Color secondaryColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 50,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 20, color: secondaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Search trench coats, knitwear, bags...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.regular14.copyWith(
                      color: secondaryColor,
                    ),
                  ),
                ),
                Icon(Icons.tune_rounded, size: 18, color: secondaryColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeCategoryChips extends StatelessWidget {
  const _HomeCategoryChips({required this.controller});

  final HomeController controller;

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
        final activeChip = controller.selectedChip.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: chips.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final chip = chips[index];
            final isSelected = activeChip == chip;
            return ChoiceChip(
              label: Text(
                chip,
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.9,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : secondaryColor,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => controller.selectChip(chip),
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
          },
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String eyebrow;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: AppTextStyles.semiBold14.copyWith(
                fontSize: 10,
                letterSpacing: 1.8,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: AppTextStyles.bold20.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            actionLabel,
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 12,
              letterSpacing: 0.8,
              color: colorScheme.primary,
              decoration: TextDecoration.underline,
              decorationColor: colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.products, required this.controller});

  final List<ProductModel> products;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return Obx(
          () => AtelierProductCard(
            product: product,
            isWishlisted: controller.isWishlisted(product.id),
            onTap: () => controller.openProductPreview(product),
            onAddTap: () => controller.addToBag(product),
            onWishlistTap: () => controller.toggleWishlist(product),
          ),
        );
      },
    );
  }
}
