import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/splash/controller/splash_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Splash screen for Zayra with Light & Dark theme support.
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
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.18),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/images/zayra_app_icon.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'ZAYRA',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bold24.copyWith(
                      letterSpacing: 4.0,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'MODERN APPAREL & STYLE',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.medium12.copyWith(
                      letterSpacing: 2.6,
                      color: secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Obx(() {
                    final error = controller.errorMessage.value;
                    return Column(
                      children: [
                        if (error == null) ...[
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
                        ],
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error ?? controller.statusText.value,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.medium12.copyWith(
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                        if (error != null)
                          TextButton(
                            onPressed: controller.start,
                            child: const Text('Retry'),
                          ),
                      ],
                    );
                  }),
                  const Spacer(),
                  Text(
                    'COLLECTION 2026',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.medium12.copyWith(
                      letterSpacing: 2.0,
                      color: secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'EVERYDAY READY-TO-WEAR',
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
          'EDITION 01',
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
              'ZAYRA STORE',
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
