import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Shared theme-aware snackbars and confirmation dialogs for Zayra.
abstract final class FeedbackHelper {
  static void showSuccess(String title, String message) {
    _show(
      title: title,
      message: message,
      icon: Icons.check_circle_outline_rounded,
      accentLight: AppColors.successLight,
      accentDark: AppColors.successDark,
    );
  }

  static void showInfo(String title, String message) {
    _show(
      title: title,
      message: message,
      icon: Icons.auto_awesome_outlined,
      accentLight: AppColors.primary,
      accentDark: AppColors.darkPrimaryAccent,
    );
  }

  static void showError(String title, String message) {
    _show(
      title: title,
      message: message,
      icon: Icons.error_outline_rounded,
      accentLight: AppColors.errorLight,
      accentDark: AppColors.errorDark,
    );
  }

  static void _show({
    required String title,
    required String message,
    required IconData icon,
    required Color accentLight,
    required Color accentDark,
  }) {
    final isDark = Get.isDarkMode;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightBackground;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final bodyColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accent = isDark ? accentDark : accentLight;

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      snackStyle: SnackStyle.FLOATING,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 16,
      backgroundColor: bgColor,
      borderColor: borderColor,
      borderWidth: 1,
      boxShadows: <BoxShadow>[
        BoxShadow(
          color: AppColors.darkBackground.withValues(
            alpha: isDark ? 0.45 : 0.12,
          ),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      icon: Container(
        width: 34,
        height: 34,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: accent),
      ),
      titleText: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.semiBold14.copyWith(color: titleColor),
      ),
      messageText: Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.regular12.copyWith(color: bodyColor, height: 1.35),
      ),
    );
  }

  static void showConfirmDialog({
    required String eyebrow,
    required String title,
    required String message,
    required IconData icon,
    required String confirmLabel,
    required VoidCallback onConfirm,
    String cancelLabel = 'CANCEL',
    bool isDestructive = false,
  }) {
    final isDark = Get.isDarkMode;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accent = isDestructive
        ? (isDark ? AppColors.errorDark : AppColors.errorLight)
        : AppColors.primary;

    showCustomDialog(
      eyebrow: eyebrow,
      title: title,
      icon: icon,
      accentColor: accent,
      content: Text(
        message,
        style: AppTextStyles.regular14.copyWith(
          height: 1.45,
          color: secondaryColor,
        ),
      ),
      actions: <Widget>[
        Expanded(
          child: OutlinedButton(
            onPressed: () => Get.back<void>(),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(cancelLabel)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              Get.back<void>();
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(confirmLabel)),
          ),
        ),
      ],
    );
  }

  static void showCustomDialog({
    required String eyebrow,
    required String title,
    required IconData icon,
    required Widget content,
    List<Widget>? actions,
    Color? accentColor,
  }) {
    final isDark = Get.isDarkMode;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightBackground;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final accent = accentColor ?? AppColors.primary;

    Get.dialog<void>(
      Dialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 20, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.semiBold14.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.6,
                              color: accent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bold20.copyWith(
                              color: titleColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                content,
                if (actions != null && actions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  Row(children: actions),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void showOptionPickerDialog({
    required String eyebrow,
    required String title,
    required IconData icon,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) {
    final isDark = Get.isDarkMode;
    final surfaceColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    showCustomDialog(
      eyebrow: eyebrow,
      title: title,
      icon: icon,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final isSelected = option == currentValue;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : borderColor,
                ),
              ),
              child: InkWell(
                onTap: () {
                  Get.back<void>();
                  onSelected(option);
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          option,
                          style: AppTextStyles.medium14.copyWith(
                            color: isSelected ? AppColors.primary : textColor,
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
