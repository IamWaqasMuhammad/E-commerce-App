import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/checkout/controller/checkout_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Order review item list, totals breakdown, and Place Order CTA card.
class CheckoutOrderSummary extends StatelessWidget {
  const CheckoutOrderSummary({super.key, required this.controller});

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
    final successColor = isDark
        ? AppColors.successDark
        : AppColors.successLight;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '3 · ORDER REVIEW (${controller.totalQuantity} ITEMS)',
              style: AppTextStyles.semiBold14.copyWith(
                fontSize: 10,
                letterSpacing: 1.8,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            ...controller.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.product.title} (${item.selectedSize}) × ${item.quantity}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.regular14.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      controller.formatPrice(item.lineTotal),
                      style: AppTextStyles.semiBold14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: borderColor),
            const SizedBox(height: 12),
            _SummaryLine(
              label: 'Subtotal',
              value: controller.formatPrice(controller.subtotal),
              secondaryColor: secondaryColor,
            ),
            if (controller.discountAmount > 0) ...[
              const SizedBox(height: 8),
              _SummaryLine(
                label: 'Promo (${controller.appliedPromoCode})',
                value: '-${controller.formatPrice(controller.discountAmount)}',
                valueColor: successColor,
                secondaryColor: secondaryColor,
              ),
            ],
            const SizedBox(height: 8),
            _SummaryLine(
              label: 'Courier Shipping',
              value: controller.shippingFee == 0
                  ? 'Complimentary'
                  : controller.formatPrice(controller.shippingFee),
              valueColor: controller.shippingFee == 0 ? successColor : null,
              secondaryColor: secondaryColor,
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: borderColor),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Payable on Delivery',
                  style: AppTextStyles.semiBold16.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  controller.formatPrice(controller.total),
                  style: AppTextStyles.bold24.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: controller.isPlacingOrder.value
                  ? null
                  : controller.placeOrder,
              child: controller.isPlacingOrder.value
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'PLACE ORDER · ${controller.formatPrice(controller.total)}',
                          style: AppTextStyles.semiBold14.copyWith(
                            letterSpacing: 1.1,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: colorScheme.onPrimary,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    required this.secondaryColor,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color secondaryColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.regular14.copyWith(color: secondaryColor),
        ),
        Text(
          value,
          style: AppTextStyles.semiBold14.copyWith(
            color: valueColor ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
