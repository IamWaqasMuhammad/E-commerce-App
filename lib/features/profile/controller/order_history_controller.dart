import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/atelier_feedback.dart';
import 'package:e_commerce_app/features/profile/repository/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Manages dedicated Order History filtering, order inspection, and 4-state UI.
class OrderHistoryController extends GetxController {
  OrderHistoryController(this._repository, this._store);

  final ProfileRepository _repository;
  final AtelierStoreService _store;

  static const List<String> statusFilters = <String>[
    'ALL',
    'PROCESSING',
    'IN TRANSIT',
    'DELIVERED',
  ];

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxString selectedStatus = 'ALL'.obs;

  RxList<OrderModel> get orders => _store.orders;
  String formatPrice(double amount) => _store.formatPrice(amount);

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    viewState.value = ViewState.loading;
    try {
      await _repository.fetchOrders();
      viewState.value = orders.isEmpty ? ViewState.empty : ViewState.data;
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  Future<void> refreshOrders() async {
    try {
      await _repository.fetchOrders();
      viewState.value = orders.isEmpty ? ViewState.empty : ViewState.data;
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  void retryLoad() {
    loadOrders();
  }

  void selectStatus(String status) {
    selectedStatus.value = status;
  }

  void resetStatusFilter() {
    selectedStatus.value = 'ALL';
  }

  List<OrderModel> get filteredOrders {
    final filter = selectedStatus.value;
    if (filter == 'ALL') return orders.toList();
    return orders
        .where((order) => order.status.toUpperCase() == filter)
        .toList();
  }

  void viewOrderDetails(OrderModel order) {
    AtelierFeedback.showCustomDialog(
      eyebrow: 'ORDER SUMMARY',
      title: order.id,
      icon: Icons.receipt_long_outlined,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailLine(label: 'Date', value: order.dateLabel),
          const SizedBox(height: 8),
          _DetailLine(label: 'Status', value: order.status),
          const SizedBox(height: 8),
          _DetailLine(label: 'Items', value: '${order.itemCount} pieces'),
          const SizedBox(height: 8),
          _DetailLine(label: 'Payment', value: order.paymentMethod),
          const SizedBox(height: 8),
          _DetailLine(label: 'Delivery', value: order.shippingAddress),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order Total', style: AppTextStyles.semiBold14),
              Text(
                formatPrice(order.total),
                style: AppTextStyles.bold20.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => Get.back<void>(),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('CLOSE'),
          ),
        ),
      ],
    );
  }

  void exploreCollection() {
    Get.offAllNamed<void>(AppRoutes.home);
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 78,
          child: Text('$label:', style: AppTextStyles.medium12),
        ),
        Expanded(child: Text(value, style: AppTextStyles.regular14)),
      ],
    );
  }
}
