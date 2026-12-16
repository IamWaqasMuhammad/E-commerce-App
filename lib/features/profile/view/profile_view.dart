import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_bottom_nav_bar.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/profile/controller/profile_controller.dart';
import 'package:e_commerce_app/features/profile/widgets/profile_header_card.dart';
import 'package:e_commerce_app/features/profile/widgets/profile_menu_section.dart';
import 'package:e_commerce_app/features/profile/widgets/profile_order_history_section.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Customer Profile screen displaying identity, theme switch, order history, and settings link.
class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: controller.refreshProfile,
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
                  trailingIcon: Icons.settings_outlined,
                  onTrailingTap: controller.openSettings,
                ),
                const SizedBox(height: 18),
                Text(
                  'CLIENT ATELIER · ACCOUNT',
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.8,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'profile_title'.tr,
                  style: AppTextStyles.bold24.copyWith(
                    color: colorScheme.onSurface,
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
          currentIndex: 4,
          cartBadgeCount: controller.cartBadgeCount,
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    AtelierStoreService.to.selectedLanguage.value;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(
          label: 'LOADING CLIENT PROFILE...',
          style: AtelierLoadingStyle.list,
        );
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Profile',
          subtitle: 'Could not retrieve your client details right now.',
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.person_outline_rounded,
          title: 'Sign In Required',
          subtitle:
              'Sign in to view your orders, saved pieces, and preferences.',
          actionLabel: 'SIGN IN',
          onAction: () => Get.offAllNamed<void>(AppRoutes.login),
        );
      case ViewState.data:
        final currentTheme = controller.themeMode.value;
        final isDarkSelected = currentTheme == ThemeMode.system
            ? isDark
            : currentTheme == ThemeMode.dark;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeaderCard(
              user: controller.user.value,
              wishlistCount: controller.wishlistCount,
              cartCount: controller.cartBadgeCount,
              orderCount: controller.orders.length,
              onEditTap: controller.openEditProfileDialog,
              onWishlistTap: controller.openWishlist,
              onCartTap: controller.openCart,
              onOrdersTap: controller.openOrderHistory,
            ),
            const SizedBox(height: 22),
            ProfileOrderHistorySection(
              orders: controller.orders.take(2).toList(),
              onOrderTap: controller.viewOrderDetails,
              onViewAllTap: controller.openOrderHistory,
            ),
            const SizedBox(height: 22),
            ProfileMenuSection(
              isDarkMode: isDarkSelected,
              wishlistCount: controller.wishlistCount,
              cartCount: controller.cartBadgeCount,
              ordersCount: controller.orders.length,
              onToggleDarkMode: controller.toggleDarkMode,
              onOpenWishlist: controller.openWishlist,
              onOpenCart: controller.openCart,
              onOpenOrderHistory: controller.openOrderHistory,
              onOpenSettings: controller.openSettings,
              onOpenConcierge: controller.openConciergeInfo,
              onSignOut: controller.confirmSignOut,
            ),
          ],
        );
    }
  }
}
