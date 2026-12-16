import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/cart/controller/cart_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Promo code box, subtotal/shipping breakdown, and checkout CTA card.
class CartSummaryCard extends StatelessWidget {
  const CartSummaryCard({super.key, required this.controller});

  final CartController controller;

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
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'privilege_code'.tr,
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 10,
              letterSpacing: 1.6,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.promoController,
                  focusNode: controller.promoFocusNode,
                  textCapitalization: TextCapitalization.characters,
                  style: AppTextStyles.regular14.copyWith(
                    color: colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Try AURELIA10 or ATELIER20',
                    fillColor: theme.scaffoldBackgroundColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 48,
                child: Obx(() {
                  final hasCode = controller.appliedPromoCode.value.isNotEmpty;
                  return ElevatedButton(
                    onPressed: hasCode
                        ? controller.removePromoCode
                        : controller.applyPromoCode,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(76, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hasCode ? 'clear'.tr : 'apply'.tr,
                        style: AppTextStyles.semiBold14.copyWith(
                          fontSize: 12,
                          letterSpacing: 0.9,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          Obx(() {
            final msg = controller.promoFeedback.value;
            if (msg.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                msg,
                style: AppTextStyles.medium12.copyWith(
                  color: controller.isPromoError.value
                      ? errorColor
                      : successColor,
                ),
              ),
            );
          }),
          const SizedBox(height: 18),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 16),
          Obx(
            () => Column(
              children: [
                _SummaryRow(
                  label: 'Subtotal (${controller.totalQuantity} items)',
                  value: controller.formatPrice(controller.subtotal),
                ),
                if (controller.discountAmount > 0) ...[
                  const SizedBox(height: 10),
                  _SummaryRow(
                    label: 'Promo (${controller.appliedPromoCode.value})',
                    value:
                        '-${controller.formatPrice(controller.discountAmount)}',
                    valueColor: successColor,
                  ),
                ],
                const SizedBox(height: 10),
                _SummaryRow(
                  label: 'courier_shipping'.tr,
                  value: controller.shippingFee == 0
                      ? 'complimentary'.tr
                      : controller.formatPrice(controller.shippingFee),
                  valueColor: controller.shippingFee == 0 ? successColor : null,
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: borderColor),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'estimated_total'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiBold16.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      controller.formatPrice(controller.total),
                      style: AppTextStyles.bold24.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: controller.confirmCheckoutOrder,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'proceed_to_checkout'.tr,
                      maxLines: 1,
                      style: AppTextStyles.semiBold14.copyWith(
                        letterSpacing: 1.2,
                        color: colorScheme.onPrimary,
                      ),
                    ),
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
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.regular14.copyWith(color: secondaryColor),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          fit: FlexFit.loose,
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.semiBold14.copyWith(
              color: valueColor ?? theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
