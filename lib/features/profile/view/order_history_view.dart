import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/profile/controller/order_history_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Dedicated Order History screen with status filtering, order details, and 4-state UI.
class OrderHistoryView extends GetView<OrderHistoryController> {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshOrders,
          color: colorScheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AtelierAppHeader(showBackButton: true),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'CLIENT ORDERS · ARCHIVE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiBold14.copyWith(
                          fontSize: 10,
                          letterSpacing: 1.8,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          '${controller.orders.length} Orders',
                          style: AppTextStyles.medium12.copyWith(
                            fontSize: 10,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'order_history'.tr,
                  style: AppTextStyles.bold24.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'order_history_subtitle'.tr,
                  style: AppTextStyles.regular14.copyWith(
                    height: 1.45,
                    color: secondaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                _OrderStatusFilterRow(controller: controller),
                const SizedBox(height: 16),
                Obx(() => _buildBody(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    AtelierStoreService.to.selectedLanguage.value;
    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(
          label: 'LOADING ORDER HISTORY...',
          style: AtelierLoadingStyle.list,
        );
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Orders',
          subtitle: 'Could not retrieve your order history right now.',
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.receipt_long_outlined,
          title: 'No Orders Yet',
          subtitle:
              'Once you place an order, its fulfillment timeline will appear here.',
          actionLabel: 'explore_archive'.tr,
          onAction: controller.exploreCollection,
        );
      case ViewState.data:
        final filtered = controller.filteredOrders;
        if (filtered.isEmpty) {
          return AtelierStateCard(
            icon: Icons.filter_alt_off_outlined,
            title: 'No Matching Orders',
            subtitle: 'No orders match the selected delivery status filter.',
            actionLabel: 'SHOW ALL',
            onAction: controller.resetStatusFilter,
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = filtered[index];
            return _OrderArchiveCard(
              order: order,
              formattedTotal: controller.formatPrice(order.total),
              onTap: () => controller.viewOrderDetails(order),
            );
          },
        );
    }
  }
}

class _OrderStatusFilterRow extends StatelessWidget {
  const _OrderStatusFilterRow({required this.controller});

  final OrderHistoryController controller;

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

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: OrderHistoryController.statusFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = OrderHistoryController.statusFilters[index];
          return Obx(() {
            final isSelected = controller.selectedStatus.value == status;
            return ChoiceChip(
              label: Text(
                status,
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.9,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : secondaryColor,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => controller.selectStatus(status),
              showCheckmark: false,
              selectedColor: theme.colorScheme.primary,
              backgroundColor: surfaceColor,
              side: BorderSide(
                color: isSelected ? theme.colorScheme.primary : borderColor,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            );
          });
        },
      ),
    );
  }
}

class _OrderArchiveCard extends StatelessWidget {
  const _OrderArchiveCard({
    required this.order,
    required this.formattedTotal,
    required this.onTap,
  });

  final OrderModel order;
  final String formattedTotal;
  final VoidCallback onTap;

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
    final statusColor = _resolveStatusColor(
      order.status,
      isDark: isDark,
      primary: colorScheme.primary,
    );

    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiBold16.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order.dateLabel} · ${order.itemCount} items',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.regular12.copyWith(
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formattedTotal,
                        style: AppTextStyles.bold20.copyWith(
                          color: colorScheme.onSurface,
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
              const SizedBox(height: 12),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: secondaryColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.shippingAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regular12.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.paymentMethod,
                    style: AppTextStyles.medium12.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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
