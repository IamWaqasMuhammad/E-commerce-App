import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';

/// Editorial atelier quote card and bespoke fitting consultation callout.
class HomeEditorialQuote extends StatelessWidget {
  const HomeEditorialQuote({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            '“Conscious tailoring is an investment in permanence, natural fibers, and the poetry of simplicity.”',
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              height: 1.55,
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'ATELIER AURELIA • CRAFT NO. 12',
            textAlign: TextAlign.center,
            style: AppTextStyles.medium12.copyWith(
              fontSize: 10,
              letterSpacing: 1.8,
              color: secondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom bespoke fitting advisory banner matching the HTML home card.
class HomeFittingServiceCard extends StatelessWidget {
  const HomeFittingServiceCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final dotBg = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight;
    final dotFg = isDark ? AppColors.darkPrimaryAccent : AppColors.primaryDark;

    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bespoke Fitting Services',
                      style: AppTextStyles.semiBold14.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Book a private virtual studio consultation with our head stylist.',
                      style: AppTextStyles.regular12.copyWith(
                        height: 1.4,
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: dotBg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Icon(Icons.straighten_rounded, size: 20, color: dotFg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
