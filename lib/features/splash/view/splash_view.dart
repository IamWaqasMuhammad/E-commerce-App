import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/splash/controller/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Editorial splash screen for Aurelia Studio with Light & Dark theme support.
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: isDark ? 0.14 : 0.10,
            child: Image.asset(
              'assets/images/splash.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.scaffoldBackgroundColor.withValues(alpha: 0.92),
                  theme.scaffoldBackgroundColor.withValues(alpha: 0.78),
                  theme.scaffoldBackgroundColor.withValues(alpha: 0.95),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  _TopEditionHeader(secondaryTextColor: secondaryTextColor),
                  const Spacer(),
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor, width: 1.2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'A',
                      style: AppTextStyles.bold24.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'AURELIA STUDIO',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bold24.copyWith(
                      letterSpacing: 4.0,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ATELIER & READY-TO-WEAR',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.medium12.copyWith(
                      letterSpacing: 2.6,
                      color: secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: colorScheme.primary,
                      backgroundColor: borderColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => Text(
                      controller.statusText.value,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.medium12.copyWith(
                        letterSpacing: 2.2,
                        color: secondaryTextColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'COLLECTION 2025 • PARIS / MILAN',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.medium12.copyWith(
                      letterSpacing: 2.0,
                      color: secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AUTUMN • WINTER ARCHIVE',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.thin12.copyWith(
                      letterSpacing: 2.0,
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

class _TopEditionHeader extends StatelessWidget {
  const _TopEditionHeader({required this.secondaryTextColor});

  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'N° 01 • ÉDITION',
          style: AppTextStyles.medium12.copyWith(
            letterSpacing: 1.8,
            color: secondaryTextColor,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'SALON PRIVÉ',
              style: AppTextStyles.medium12.copyWith(
                letterSpacing: 1.8,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
