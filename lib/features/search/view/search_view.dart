import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_product_card.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/search/controller/search_controller.dart';
import 'package:e_commerce_app/features/search/widgets/search_recent_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Instant search & discovery screen matching HTML Screen 9.
class SearchView extends GetView<AtelierSearchController> {
  const SearchView({super.key});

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

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AtelierAppHeader(showBackButton: true),
              const SizedBox(height: 18),
              TextField(
                controller: controller.searchTextController,
                focusNode: controller.searchFocusNode,
                textInputAction: TextInputAction.search,
                onChanged: controller.onQueryChanged,
                onSubmitted: controller.submitSearch,
                style: AppTextStyles.regular14.copyWith(
                  color: colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Search trench coats, cashmere, leather...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: secondaryColor,
                  ),
                  suffixIcon: Obx(
                    () => controller.query.value.isNotEmpty
                        ? IconButton(
                            onPressed: controller.clearQuery,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: secondaryColor,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'SUGGESTIONS',
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.8,
                  color: secondaryColor,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: CatalogConstants.searchSuggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final suggestion =
                        CatalogConstants.searchSuggestions[index];
                    return Obx(() {
                      final isActive =
                          controller.query.value.toLowerCase() ==
                          suggestion.toLowerCase();
                      return ChoiceChip(
                        label: Text(
                          suggestion,
                          style: AppTextStyles.medium12.copyWith(
                            color: isActive
                                ? colorScheme.onPrimary
                                : colorScheme.onSurface,
                          ),
                        ),
                        selected: isActive,
                        showCheckmark: false,
                        selectedColor: colorScheme.primary,
                        backgroundColor: surfaceColor,
                        side: BorderSide(
                          color: isActive ? colorScheme.primary : borderColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                        onSelected: (_) => controller.applyQuery(suggestion),
                      );
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              _ApiFilterChipsRow(controller: controller),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'INSTANT PREVIEW',
                    style: AppTextStyles.semiBold14.copyWith(
                      fontSize: 10,
                      letterSpacing: 1.8,
                      color: colorScheme.primary,
                    ),
                  ),
                  Obx(
                    () => Text(
                      '${controller.results.length} pieces',
                      style: AppTextStyles.regular12.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(() => _buildPreviewResults(context)),
              const SizedBox(height: 24),
              SearchHistoryAndTrends(controller: controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewResults(BuildContext context) {
    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(label: 'SEARCHING ARCHIVE...');
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Search Unavailable',
          subtitle: controller.errorMessage.value,
          actionLabel: 'RETRY',
          onAction: controller.retrySearch,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.search_off_rounded,
          title: 'No Matching Pieces',
          subtitle:
              'No garments matched "${controller.query.value}". Try another keyword or trend.',
          actionLabel: 'CLEAR SEARCH',
          onAction: controller.clearQuery,
        );
      case ViewState.data:
        final items = controller.results;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final product = items[index];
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
}

class _ApiFilterChipsRow extends StatelessWidget {
  const _ApiFilterChipsRow({required this.controller});

  final AtelierSearchController controller;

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
        Text(
          'GENDER & TYPE FILTERS',
          style: AppTextStyles.semiBold14.copyWith(
            fontSize: 10,
            letterSpacing: 1.8,
            color: secondaryColor,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AtelierSearchController.genderFilters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final gender = AtelierSearchController.genderFilters[index];
              return Obx(() {
                final isSelected = controller.selectedGender.value == gender;
                return ChoiceChip(
                  label: Text(
                    gender.toUpperCase(),
                    style: AppTextStyles.semiBold14.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.8,
                      color: isSelected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                    ),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: colorScheme.primary,
                  backgroundColor: surfaceColor,
                  side: BorderSide(
                    color: isSelected ? colorScheme.primary : borderColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                  onSelected: (_) => controller.selectGender(gender),
                );
              });
            },
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AtelierSearchController.typeFilters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final type = AtelierSearchController.typeFilters[index];
              return Obx(() {
                final isSelected = controller.selectedType.value == type;
                return ChoiceChip(
                  label: Text(
                    type.toUpperCase(),
                    style: AppTextStyles.medium12.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.8,
                      color: isSelected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                    ),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: colorScheme.primary,
                  backgroundColor: surfaceColor,
                  side: BorderSide(
                    color: isSelected ? colorScheme.primary : borderColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                  onSelected: (_) => controller.selectType(type),
                );
              });
            },
          ),
        ),
      ],
    );
  }
}
