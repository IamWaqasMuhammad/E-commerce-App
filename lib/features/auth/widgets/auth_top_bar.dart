import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:material_ui/material_ui.dart';

/// Editorial top navigation bar shared across authentication screens.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({
    super.key,
    required this.onBack,
    this.centerLabel,
    this.trailingText,
    this.trailingIcon,
    this.onTrailingTap,
  });

  final VoidCallback onBack;
  final String? centerLabel;
  final String? trailingText;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CircleIconButton(
          icon: Icons.arrow_back_rounded,
          onTap: onBack,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          iconColor: theme.colorScheme.onSurface,
        ),
        if (centerLabel != null)
          Text(
            centerLabel!,
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 11,
              letterSpacing: 1.8,
              color: theme.colorScheme.primary,
            ),
          )
        else
          const SizedBox.shrink(),
        if (trailingIcon != null)
          _CircleIconButton(
            icon: trailingIcon!,
            onTap: onTrailingTap ?? () {},
            surfaceColor: surfaceColor,
            borderColor: borderColor,
            iconColor: theme.colorScheme.onSurface,
          )
        else if (trailingText != null)
          Text(
            trailingText!,
            style: AppTextStyles.medium12.copyWith(
              letterSpacing: 1.5,
              color: secondaryTextColor,
            ),
          )
        else
          const SizedBox(width: 44),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    required this.surfaceColor,
    required this.borderColor,
    required this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color surfaceColor;
  final Color borderColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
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
    );
  }
}
