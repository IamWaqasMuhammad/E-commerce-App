import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Shared top app bar matching the Zayra header layout.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.showBackButton = false,
    this.onBackTap,
    this.trailingIcon = Icons.person_outline_rounded,
    this.onTrailingTap,
  });

  final bool showBackButton;
  final VoidCallback? onBackTap;
  final IconData trailingIcon;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final iconColor = theme.colorScheme.onSurface;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _HeaderCircleButton(
          icon: showBackButton
              ? Icons.arrow_back_rounded
              : (isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          tooltip: showBackButton ? 'Back' : 'Toggle theme',
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          iconColor: iconColor,
          onTap:
              onBackTap ??
              (showBackButton
                  ? () => Get.back<void>()
                  : () => AppStoreService.to.setThemeMode(
                      isDark ? ThemeMode.light : ThemeMode.dark,
                    )),
        ),
        Text(
          'ZAYRA',
          style: AppTextStyles.semiBold14.copyWith(
            fontSize: 14,
            letterSpacing: 3.0,
            color: iconColor,
          ),
        ),
        _HeaderCircleButton(
          icon: trailingIcon,
          tooltip: 'Action',
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          iconColor: iconColor,
          onTap: onTrailingTap ?? () => Get.toNamed<void>(AppRoutes.profile),
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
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
            width: 44,
            height: 44,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}
