import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/checkout/controller/checkout_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Delivery speed and Cash on Delivery (COD) payment method selector card.
class CheckoutPaymentCard extends StatelessWidget {
  const CheckoutPaymentCard({super.key, required this.controller});

  final CheckoutController controller;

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
            '2 · DELIVERY & PAYMENT',
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 10,
              letterSpacing: 1.8,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Courier Speed',
            style: AppTextStyles.semiBold14.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Obx(() {
            final method = controller.selectedDeliveryMethod.value;
            return Column(
              children: [
                _SelectableOptionTile(
                  icon: Icons.local_shipping_outlined,
                  title: 'Standard Delivery',
                  subtitle:
                      '3–5 business days · Free over ${controller.freeShippingThresholdLabel}',
                  selected: method == 'standard',
                  borderColor: borderColor,
                  secondaryColor: secondaryColor,
                  onTap: () => controller.selectDeliveryMethod('standard'),
                ),
                const SizedBox(height: 8),
                _SelectableOptionTile(
                  icon: Icons.bolt_rounded,
                  title:
                      'Express Priority Courier (+${controller.expressSurchargeLabel})',
                  subtitle: '1–2 business days · Priority dispatch',
                  selected: method == 'express',
                  borderColor: borderColor,
                  secondaryColor: secondaryColor,
                  onTap: () => controller.selectDeliveryMethod('express'),
                ),
              ],
            );
          }),
          const SizedBox(height: 16),
          Text(
            'Payment Method',
            style: AppTextStyles.semiBold14.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Obx(() {
            final payment = controller.selectedPaymentMethod.value;
            return Column(
              children: [
                _SelectableOptionTile(
                  icon: Icons.payments_outlined,
                  title: 'Cash on Delivery',
                  subtitle: 'Pay in cash when your parcel arrives',
                  selected: payment == 'Cash on Delivery',
                  borderColor: borderColor,
                  secondaryColor: secondaryColor,
                  onTap: () =>
                      controller.selectPaymentMethod('Cash on Delivery'),
                ),
                const SizedBox(height: 8),
                _SelectableOptionTile(
                  icon: Icons.credit_card_outlined,
                  title: 'Card on Delivery (POS)',
                  subtitle: 'Tap or insert card with courier upon delivery',
                  selected: payment == 'Card on Delivery (POS)',
                  borderColor: borderColor,
                  secondaryColor: secondaryColor,
                  onTap: () =>
                      controller.selectPaymentMethod('Card on Delivery (POS)'),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _SelectableOptionTile extends StatelessWidget {
  const _SelectableOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.borderColor,
    required this.secondaryColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final Color borderColor;
  final Color secondaryColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? colorScheme.primary : borderColor,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? colorScheme.primary : secondaryColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.semiBold14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.regular12.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? colorScheme.primary : secondaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
