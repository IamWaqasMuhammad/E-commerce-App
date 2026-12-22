import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:material_ui/material_ui.dart';

/// Color tone, size selector pills with Size Guide trigger, and quantity stepper.
class ProductVariantSelector extends StatelessWidget {
  const ProductVariantSelector({
    super.key,
    required this.colors,
    required this.sizes,
    required this.selectedColor,
    required this.selectedSize,
    required this.quantity,
    required this.onColorSelected,
    required this.onSizeSelected,
    required this.onIncrementQuantity,
    required this.onDecrementQuantity,
    required this.onSizeGuideTap,
  });

  final List<String> colors;
  final List<String> sizes;
  final String selectedColor;
  final String selectedSize;
  final int quantity;
  final ValueChanged<String> onColorSelected;
  final ValueChanged<String> onSizeSelected;
  final VoidCallback onIncrementQuantity;
  final VoidCallback onDecrementQuantity;
  final VoidCallback onSizeGuideTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COLORWAY',
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 10,
              letterSpacing: 1.6,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: colors.map((colorLabel) {
              final active = colorLabel == selectedColor;
              return ChoiceChip(
                label: Text(
                  colorLabel,
                  style: AppTextStyles.medium12.copyWith(
                    color: active
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
                ),
                selected: active,
                showCheckmark: false,
                selectedColor: colorScheme.primary,
                backgroundColor: theme.scaffoldBackgroundColor,
                side: BorderSide(
                  color: active ? colorScheme.primary : borderColor,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
                onSelected: (_) => onColorSelected(colorLabel),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SELECT SIZE',
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.6,
                  color: secondaryColor,
                ),
              ),
              GestureDetector(
                onTap: onSizeGuideTap,
                child: Text(
                  'SIZE GUIDE',
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    color: colorScheme.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sizes.map((size) {
              final active = size == selectedSize;
              return InkWell(
                onTap: () => onSizeSelected(size),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? colorScheme.primary
                        : theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: active ? colorScheme.primary : borderColor,
                    ),
                  ),
                  child: Text(
                    size,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.semiBold14.copyWith(
                      fontSize: 12,
                      color: active
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quantity',
                style: AppTextStyles.semiBold14.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: onDecrementQuantity,
                      tooltip: 'Decrease quantity',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.remove_rounded, size: 17),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '$quantity',
                        style: AppTextStyles.semiBold14.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onIncrementQuantity,
                      tooltip: 'Increase quantity',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.add_rounded, size: 17),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
