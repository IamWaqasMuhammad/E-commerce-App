import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:material_ui/material_ui.dart';

/// Four-bar password strength meter matching the HTML Sign Up security indicator.
class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.strength,
    required this.label,
  });

  final int strength;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final inactiveBarColor = isDark
        ? AppColors.darkBorder
        : AppColors.lightBorder;
    final successColor = isDark
        ? AppColors.successDark
        : AppColors.successLight;
    final warningColor = isDark
        ? AppColors.warningDark
        : AppColors.warningLight;
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final Color activeColor = switch (strength) {
      <= 1 => errorColor,
      2 => warningColor,
      3 => theme.colorScheme.primary,
      _ => successColor,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List<Widget>.generate(4, (index) {
            final isFilled = index < strength;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 4,
                margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                decoration: BoxDecoration(
                  color: isFilled ? activeColor : inactiveBarColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Text(
          'Security rating: $label',
          style: AppTextStyles.medium12.copyWith(
            color: strength == 0 ? secondaryColor : activeColor,
          ),
        ),
      ],
    );
  }
}
