import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/checkout/controller/checkout_controller.dart';
import 'package:e_commerce_app/features/checkout/widgets/checkout_order_summary.dart';
import 'package:e_commerce_app/features/checkout/widgets/checkout_payment_card.dart';
import 'package:e_commerce_app/features/checkout/widgets/checkout_shipping_form.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full Checkout screen supporting shipping validation, COD payment, and order confirmation.
class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AtelierAppHeader(showBackButton: true),
              const SizedBox(height: 18),
              Text(
                'ATELIER CHECKOUT · COD',
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.8,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Checkout',
                style: AppTextStyles.bold24.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Confirm your delivery address and preferred pay-on-delivery option.',
                style: AppTextStyles.regular14.copyWith(
                  height: 1.45,
                  color: secondaryColor,
                ),
              ),
              const SizedBox(height: 18),
              Obx(() => _buildBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final placed = controller.placedOrder.value;
    if (placed != null) {
      return _OrderConfirmedCard(
        order: placed,
        formattedTotal: controller.formatPrice(placed.total),
        onViewOrders: controller.viewOrders,
        onContinueShopping: controller.continueShopping,
      );
    }

    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(
          label: 'PREPARING CHECKOUT...',
          style: AtelierLoadingStyle.list,
        );
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Checkout Unavailable',
          subtitle: 'Could not prepare your order summary right now.',
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.shopping_bag_outlined,
          title: 'No Items to Checkout',
          subtitle: 'Add pieces to your shopping bag before checking out.',
          actionLabel: 'EXPLORE ARCHIVE',
          onAction: () => Get.offAllNamed<void>(AppRoutes.home),
        );
      case ViewState.data:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckoutShippingForm(controller: controller),
            const SizedBox(height: 16),
            CheckoutPaymentCard(controller: controller),
            const SizedBox(height: 16),
            CheckoutOrderSummary(controller: controller),
          ],
        );
    }
  }
}

class _OrderConfirmedCard extends StatelessWidget {
  const _OrderConfirmedCard({
    required this.order,
    required this.formattedTotal,
    required this.onViewOrders,
    required this.onContinueShopping,
  });

  final OrderModel order;
  final String formattedTotal;
  final VoidCallback onViewOrders;
  final VoidCallback onContinueShopping;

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
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: successColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(Icons.verified_rounded, size: 32, color: successColor),
          ),
          const SizedBox(height: 14),
          Text(
            'ORDER CONFIRMED',
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 10,
              letterSpacing: 1.8,
              color: successColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            order.id,
            style: AppTextStyles.bold24.copyWith(color: colorScheme.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            'Your parcel (${order.itemCount} items · $formattedTotal via ${order.paymentMethod}) will be dispatched to ${order.shippingAddress}.',
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              height: 1.5,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: onViewOrders,
            child: const Text('VIEW ORDER HISTORY'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onContinueShopping,
            child: const Text('CONTINUE SHOPPING'),
          ),
        ],
      ),
    );
  }
}
