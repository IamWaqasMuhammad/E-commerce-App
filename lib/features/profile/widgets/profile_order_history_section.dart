import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Order history list section with semantic status badges and detail inspection.
class ProfileOrderHistorySection extends StatelessWidget {
  const ProfileOrderHistorySection({
    super.key,
    required this.orders,
    required this.onOrderTap,
    this.onViewAllTap,
  });

  final List<OrderModel> orders;
  final ValueChanged<OrderModel> onOrderTap;
  final VoidCallback? onViewAllTap;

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ORDER ARCHIVE',
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.8,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'recent_orders'.tr,
                  style: AppTextStyles.bold20.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            if (onViewAllTap != null)
              TextButton(
                onPressed: onViewAllTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'VIEW ALL ›',
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 12,
                    letterSpacing: 0.8,
                    color: colorScheme.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (orders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              'No orders placed yet. Your Cash on Delivery orders will appear here.',
              style: AppTextStyles.regular14.copyWith(color: secondaryColor),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final order = orders[index];
              final statusColor = _resolveStatusColor(
                order.status,
                isDark: isDark,
                primary: colorScheme.primary,
              );

              return Material(
                color: surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: borderColor),
                ),
                child: InkWell(
                  onTap: () => onOrderTap(order),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.local_shipping_outlined,
                            size: 20,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.id,
                                style: AppTextStyles.semiBold14.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${order.dateLabel} · ${order.itemCount} items',
                                style: AppTextStyles.regular12.copyWith(
                                  color: secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Obx(
                              () => Text(
                                AtelierStoreService.to.formatPrice(order.total),
                                style: AppTextStyles.semiBold16.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                order.status.toUpperCase(),
                                style: AppTextStyles.semiBold14.copyWith(
                                  fontSize: 9,
                                  letterSpacing: 0.8,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Color _resolveStatusColor(
    String status, {
    required bool isDark,
    required Color primary,
  }) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return isDark ? AppColors.successDark : AppColors.successLight;
      case 'in transit':
      case 'processing':
        return isDark ? AppColors.warningDark : AppColors.warningLight;
      default:
        return primary;
    }
  }
}
