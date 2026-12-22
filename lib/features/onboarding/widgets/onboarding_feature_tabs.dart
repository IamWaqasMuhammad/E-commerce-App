import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/onboarding/controller/onboarding_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Interactive 3-segment atelier feature selector bar matching the HTML design.
class OnboardingFeatureTabs extends StatelessWidget {
  const OnboardingFeatureTabs({super.key, required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final activeColor = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight;
    final activeTextColor = isDark
        ? AppColors.darkPrimaryAccent
        : AppColors.primaryDark;
    final inactiveTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Obx(
        () => Row(
          children: List<Widget>.generate(
            OnboardingController.featureHighlights.length,
            (index) {
              final isSelected = controller.selectedFeatureIndex.value == index;
              final label = OnboardingController.featureHighlights[index];
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectFeature(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor
                          : theme.colorScheme.surface.withValues(alpha: 0.0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiBold14.copyWith(
                        fontSize: 11,
                        letterSpacing: 0.6,
                        color: isSelected ? activeTextColor : inactiveTextColor,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
