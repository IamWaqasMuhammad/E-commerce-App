import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/cart/repository/cart_repository.dart';
import 'package:e_commerce_app/features/checkout/repository/checkout_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages shipping address validation, delivery/payment choices, and order placement.
class CheckoutController extends GetxController {
  CheckoutController(this._repository, this._store);

  final CheckoutRepository _repository;
  final AppStoreService _store;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final FocusNode fullNameFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode addressFocus = FocusNode();
  final FocusNode cityFocus = FocusNode();
  final FocusNode postalCodeFocus = FocusNode();
  final FocusNode notesFocus = FocusNode();

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxString selectedDeliveryMethod = 'standard'.obs;
  final RxString selectedPaymentMethod = 'Cash on Delivery'.obs;
  final RxBool isPlacingOrder = false.obs;
  final Rxn<OrderModel> placedOrder = Rxn<OrderModel>();

  RxList<CartItemModel> get items => _store.cartItems;
  int get totalQuantity => _store.cartTotalQuantity;
  double get subtotal => _store.cartSubtotal;
  String get appliedPromoCode => _store.appliedPromoCode.value;
  double get discountAmount => subtotal * _store.promoDiscountRate.value;

  double get shippingFee {
    if (items.isEmpty) return 0;
    final base = _repository.calculateStandardShipping(subtotal);
    if (selectedDeliveryMethod.value == 'express') {
      return base + CheckoutRepository.expressCourierSurcharge;
    }
    return base;
  }

  double get total => (subtotal - discountAmount + shippingFee).clamp(0, 1e9);

  String formatPrice(double amount) => _store.formatPrice(amount);
  String get freeShippingThresholdLabel =>
      formatPrice(CartRepository.freeShippingThreshold);
  String get expressSurchargeLabel =>
      formatPrice(CheckoutRepository.expressCourierSurcharge);

  @override
  void onInit() {
    super.onInit();
    _prefillShippingForm();
    loadCheckout();
  }

  void _prefillShippingForm() {
    final user = _store.userProfile.value;
    fullNameController.text = user.name;
    phoneController.text = user.phone;
    final parts = user.location.split(',');
    if (parts.length >= 2) {
      addressController.text = parts.first.trim();
      cityController.text = parts.sublist(1).join(',').trim();
    } else {
      addressController.text = user.location.trim();
      cityController.text = '';
    }
    postalCodeController.text = '';
  }

  Future<void> loadCheckout() async {
    viewState.value = ViewState.loading;
    try {
      await _repository.loadCheckoutItems();
      viewState.value = items.isEmpty ? ViewState.empty : ViewState.data;
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  void retryLoad() {
    loadCheckout();
  }

  void selectDeliveryMethod(String method) {
    selectedDeliveryMethod.value = method;
  }

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  String? validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label.';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter a contact phone number.';
    if (trimmed.length < 7) return 'Enter a valid phone number.';
    return null;
  }

  Future<void> placeOrder() async {
    if (isPlacingOrder.value || items.isEmpty) return;
    if (!(formKey.currentState?.validate() ?? false)) {
      FeedbackHelper.showError(
        'Missing Delivery Details',
        'Please complete all required shipping fields.',
      );
      return;
    }

    isPlacingOrder.value = true;
    final formattedAddress =
        '${addressController.text.trim()}, ${cityController.text.trim()} ${postalCodeController.text.trim()}';

    try {
      final order = await _repository.submitOrder(
        total: total,
        itemCount: totalQuantity,
        shippingAddress: formattedAddress,
        paymentMethod: selectedPaymentMethod.value,
      );
      if (isClosed) return;
      placedOrder.value = order;
      FeedbackHelper.showSuccess(
        'Order Placed · ${order.id}',
        'Thank you! Your Cash on Delivery order is confirmed.',
      );
    } catch (_) {
      if (!isClosed) {
        FeedbackHelper.showError(
          'Order Could Not Be Placed',
          'Please try again.',
        );
      }
    } finally {
      isPlacingOrder.value = false;
    }
  }

  void viewOrders() {
    Get.offAllNamed<void>(AppRoutes.profile);
  }

  void continueShopping() {
    Get.offAllNamed<void>(AppRoutes.home);
  }

  @override
  void onClose() {
    fullNameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    postalCodeController.dispose();
    notesController.dispose();
    fullNameFocus.dispose();
    phoneFocus.dispose();
    addressFocus.dispose();
    cityFocus.dispose();
    postalCodeFocus.dispose();
    notesFocus.dispose();
    super.onClose();
  }
}
