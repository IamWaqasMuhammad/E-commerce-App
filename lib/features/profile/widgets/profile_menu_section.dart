import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Account preference and quick-navigation menu section on the Profile screen.
class ProfileMenuSection extends StatelessWidget {
  const ProfileMenuSection({
    super.key,
    required this.isDarkMode,
    required this.wishlistCount,
    required this.cartCount,
    required this.ordersCount,
    required this.onToggleDarkMode,
    required this.onOpenWishlist,
    required this.onOpenCart,
    required this.onOpenOrderHistory,
    required this.onOpenSettings,
    required this.onOpenConcierge,
    required this.onSignOut,
  });

  final bool isDarkMode;
  final int wishlistCount;
  final int cartCount;
  final int ordersCount;
  final ValueChanged<bool> onToggleDarkMode;
  final VoidCallback onOpenWishlist;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenOrderHistory;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenConcierge;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ACCOUNT & PREFERENCES',
          style: AppTextStyles.semiBold14.copyWith(
            fontSize: 10,
            letterSpacing: 1.8,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SwitchListTile.adaptive(
                value: isDarkMode,
                onChanged: onToggleDarkMode,
                secondary: Icon(
                  isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_outlined,
                  color: colorScheme.primary,
                ),
                title: Text(
                  'dark_mode_appearance'.tr,
                  style: AppTextStyles.medium14.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  isDarkMode ? 'Atelier Noir active' : 'Atelier Ivory active',
                  style: AppTextStyles.regular12,
                ),
                activeThumbColor: colorScheme.primary,
              ),
              Divider(height: 1, color: borderColor),
              _MenuTile(
                icon: Icons.receipt_long_outlined,
                title: 'order_history'.tr,
                trailingText: '$ordersCount orders',
                onTap: onOpenOrderHistory,
              ),
              Divider(height: 1, color: borderColor),
              _MenuTile(
                icon: Icons.favorite_outline_rounded,
                title: 'saved_wishlist'.tr,
                trailingText: '$wishlistCount saved',
                onTap: onOpenWishlist,
              ),
              Divider(height: 1, color: borderColor),
              _MenuTile(
                icon: Icons.shopping_bag_outlined,
                title: 'shopping_bag'.tr,
                trailingText: '$cartCount items',
                onTap: onOpenCart,
              ),
              Divider(height: 1, color: borderColor),
              _MenuTile(
                icon: Icons.settings_outlined,
                title: 'app_settings'.tr,
                subtitle: 'theme_language_alerts'.tr,
                onTap: onOpenSettings,
              ),
              Divider(height: 1, color: borderColor),
              _MenuTile(
                icon: Icons.support_agent_outlined,
                title: 'atelier_concierge'.tr,
                onTap: onOpenConcierge,
              ),
              Divider(height: 1, color: borderColor),
              _MenuTile(
                icon: Icons.logout_rounded,
                title: 'sign_out'.tr,
                iconColor: errorColor,
                titleColor: errorColor,
                showChevron: false,
                onTap: onSignOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailingText,
    this.iconColor,
    this.titleColor,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;
  final String? trailingText;
  final Color? iconColor;
  final Color? titleColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        size: 21,
        color: iconColor ?? theme.colorScheme.onSurface,
      ),
      title: Text(
        title,
        style: AppTextStyles.medium14.copyWith(
          color: titleColor ?? theme.colorScheme.onSurface,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.regular12.copyWith(color: secondaryColor),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 100),
              child: Text(
                trailingText!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.regular12.copyWith(color: secondaryColor),
              ),
            ),
          if (showChevron) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: secondaryColor),
          ],
        ],
      ),
    );
  }
}
