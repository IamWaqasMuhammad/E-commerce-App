import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/onboarding/controller/onboarding_controller.dart';
import 'package:e_commerce_app/features/onboarding/widgets/onboarding_feature_tabs.dart';
import 'package:e_commerce_app/features/onboarding/widgets/onboarding_hero_carousel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Welcome & Onboarding screen presenting Aurelia Studio capsule highlights.
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mediaHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = (mediaHeight * 0.44).clamp(280.0, 410.0);

    return Scaffold(
      body: Column(
        children: [
          OnboardingHeroCarousel(controller: controller, height: heroHeight),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Obx(() {
                    final slide = OnboardingController
                        .slides[controller.currentPage.value];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            slide.pillLabel,
                            style: AppTextStyles.semiBold14.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.5,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Obx(() {
                    final slide = OnboardingController
                        .slides[controller.currentPage.value];
                    return Text(
                      slide.title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bold24.copyWith(
                        height: 1.22,
                        color: colorScheme.onSurface,
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  Obx(() {
                    final slide = OnboardingController
                        .slides[controller.currentPage.value];
                    return Text(
                      slide.subtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.regular14.copyWith(
                        height: 1.5,
                        color: secondaryTextColor,
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  OnboardingFeatureTabs(controller: controller),
                  const SizedBox(height: 22),
                  Obx(
                    () => ElevatedButton(
                      onPressed: controller.nextOrExplore,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            controller.isLastPage
                                ? 'EXPLORE COLLECTION'
                                : 'CONTINUE',
                            style: AppTextStyles.semiBold16.copyWith(
                              letterSpacing: 1.2,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: colorScheme.onPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: AppTextStyles.regular14.copyWith(
                          color: secondaryTextColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: controller.goToLogin,
                        child: Text(
                          'Sign In',
                          style: AppTextStyles.semiBold14.copyWith(
                            color: colorScheme.primary,
                            decoration: TextDecoration.underline,
                            decorationColor: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'PURE FIBERS • HAND FINISHED • LIMITED EDITION',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.medium12.copyWith(
                      fontSize: 10,
                      letterSpacing: 1.6,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
