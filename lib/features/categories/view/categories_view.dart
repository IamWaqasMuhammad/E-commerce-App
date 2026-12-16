import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_bottom_nav_bar.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/categories/controller/categories_controller.dart';
import 'package:e_commerce_app/features/categories/widgets/category_tile_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Collections & Categories taxonomy view with live filtering & 4-state UI.
class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({super.key});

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
        child: SingleChildScrollView(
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
                  Text(
                    'TAXONOMY & EDITION 04',
                    style: AppTextStyles.semiBold14.copyWith(
                      fontSize: 10,
                      letterSpacing: 1.8,
                      color: colorScheme.primary,
                    ),
                  ),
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
                        '${controller.filteredDepartments.length} Disciplines',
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
                'Collections & Categories',
                style: AppTextStyles.bold24.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Explore 6 curated departments crafted with tactile precision.',
                style: AppTextStyles.regular14.copyWith(
                  height: 1.45,
                  color: secondaryColor,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.searchController,
                focusNode: controller.searchFocusNode,
                style: AppTextStyles.regular14.copyWith(
                  color: colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Find a department or style...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: secondaryColor,
                  ),
                  suffixIcon: Obx(
                    () => controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            onPressed: controller.clearSearch,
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
              const SizedBox(height: 14),
              _DisciplineFilterRow(controller: controller),
              const SizedBox(height: 18),
              Obx(() => _buildBody(context)),
              const SizedBox(height: 20),
              _ConciergeConsultCard(onTap: controller.requestConsultation),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => AtelierBottomNavBar(
          currentIndex: 1,
          cartBadgeCount: controller.cartBadgeCount,
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(label: 'LOADING DEPARTMENTS...');
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Categories',
          subtitle: controller.errorMessage.value,
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.grid_off_rounded,
          title: 'No Departments Found',
          subtitle: 'No collections are currently available.',
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
        );
      case ViewState.data:
        final departments = controller.filteredDepartments;
        if (departments.isEmpty) {
          return AtelierStateCard(
            icon: Icons.search_off_rounded,
            title: 'No Matching Department',
            subtitle:
                'No curated departments match your current filter or keyword.',
            actionLabel: 'RESET FILTERS',
            onAction: controller.resetFilters,
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: departments.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.84,
          ),
          itemBuilder: (context, index) {
            final dept = departments[index];
            return CategoryTileCard(
              department: dept,
              onTap: () => controller.openDepartment(dept),
            );
          },
        );
    }
  }
}

class _DisciplineFilterRow extends StatelessWidget {
  const _DisciplineFilterRow({required this.controller});

  final CategoriesController controller;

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
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: CatalogConstants.categoryDisciplineChips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final discipline = CatalogConstants.categoryDisciplineChips[index];
          return Obx(() {
            final isSelected =
                controller.selectedDiscipline.value == discipline;
            return ChoiceChip(
              label: Text(
                discipline,
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : secondaryColor,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => controller.selectDiscipline(discipline),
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
      ),
    );
  }
}

class _ConciergeConsultCard extends StatelessWidget {
  const _ConciergeConsultCard({required this.onTap});

  final VoidCallback onTap;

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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '✦ BESPOKE CONCIERGE',
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 10,
              letterSpacing: 1.6,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Looking for a personal fitting?',
            style: AppTextStyles.semiBold16.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Connect with our atelier stylists for private wardrobe curation.',
            style: AppTextStyles.regular12.copyWith(
              height: 1.45,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onTap,
            child: Text(
              'REQUEST CONSULTATION →',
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
      ),
    );
  }
}
