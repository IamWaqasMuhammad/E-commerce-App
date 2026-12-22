import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/onboarding/controller/onboarding_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Full-bleed swipeable editorial hero image carousel for onboarding slides.
class OnboardingHeroCarousel extends StatelessWidget {
  const OnboardingHeroCarousel({
    super.key,
    required this.controller,
    required this.height,
  });

  final OnboardingController controller;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final overlaySurface = theme.scaffoldBackgroundColor;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
            child: PageView.builder(
              controller: controller.pageController,
              itemCount: OnboardingController.slides.length,
              onPageChanged: controller.onPageChanged,
              itemBuilder: (context, index) {
                final slide = OnboardingController.slides[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      slide.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.checkroom_outlined,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            overlaySurface.withValues(alpha: 0.45),
                            overlaySurface.withValues(alpha: 0.0),
                            overlaySurface.withValues(alpha: 0.60),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            color: overlaySurface.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            slide.editionLabel,
                            style: AppTextStyles.medium12.copyWith(
                              letterSpacing: 1.4,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        );
                      }),
                      TextButton(
                        onPressed: controller.skipOnboarding,
                        style: TextButton.styleFrom(
                          backgroundColor: overlaySurface.withValues(
                            alpha: 0.85,
                          ),
                          foregroundColor: theme.colorScheme.onSurface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: Text(
                          'SKIP',
                          style: AppTextStyles.semiBold14.copyWith(
                            fontSize: 12,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(
                        OnboardingController.slides.length,
                        (index) {
                          final isActive =
                              controller.currentPage.value == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? theme.colorScheme.primary
                                  : overlaySurface.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        },
                      ),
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
