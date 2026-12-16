import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/atelier_feedback.dart';
import 'package:e_commerce_app/features/cart/repository/cart_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Manages shopping bag items, quantity steppers, promo codes, and checkout navigation.
class CartController extends GetxController {
  CartController(this._repository, this._store);

  final CartRepository _repository;
  final AtelierStoreService _store;

  final TextEditingController promoController = TextEditingController();
  final FocusNode promoFocusNode = FocusNode();

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxString promoFeedback = ''.obs;
  final RxBool isPromoError = false.obs;

  RxList<CartItemModel> get items => _store.cartItems;
  RxString get appliedPromoCode => _store.appliedPromoCode;
  RxDouble get discountRate => _store.promoDiscountRate;

  int get totalQuantity => _store.cartTotalQuantity;
  double get subtotal => _store.cartSubtotal;
  double get discountAmount => subtotal * discountRate.value;

  double get shippingFee {
    if (items.isEmpty) return 0;
    return subtotal >= CartRepository.freeShippingThreshold
        ? 0
        : CartRepository.standardShippingFee;
  }

  double get total => (subtotal - discountAmount + shippingFee).clamp(0, 1e9);

  double get remainingForFreeShipping =>
      (CartRepository.freeShippingThreshold - subtotal).clamp(
        0,
        CartRepository.freeShippingThreshold,
      );

  double get freeShippingProgress =>
      (subtotal / CartRepository.freeShippingThreshold).clamp(0.0, 1.0);

  String formatPrice(double amount) => _store.formatPrice(amount);

  @override
  void onInit() {
    super.onInit();
    if (_store.appliedPromoCode.value.isNotEmpty) {
      promoController.text = _store.appliedPromoCode.value;
    }
    loadCart();
  }

  Future<void> loadCart() async {
    viewState.value = ViewState.loading;
    try {
      await _repository.fetchCartItems();
      _syncViewState();
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  Future<void> refreshCart() async {
    try {
      await _repository.fetchCartItems();
      _syncViewState();
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  void retryLoad() {
    loadCart();
  }

  void incrementQuantity(CartItemModel item) {
    _repository.incrementItem(item);
    _syncViewState();
  }

  void decrementQuantity(CartItemModel item) {
    _repository.decrementItem(item);
    _syncViewState();
  }

  void updateItemSize(CartItemModel item, String newSize) {
    _repository.updateSize(item, newSize);
  }

  void removeItem(CartItemModel item) {
    _repository.removeItem(item);
    _syncViewState();
    AtelierFeedback.showInfo(
      'Removed from Bag',
      '${item.product.title} was removed from your bag.',
    );
  }

  void saveForLater(CartItemModel item) {
    _repository.saveForLater(item);
    _syncViewState();
    AtelierFeedback.showInfo(
      'Saved to Wishlist',
      '${item.product.title} moved to your wishlist.',
    );
  }

  void applyPromoCode() {
    final code = promoController.text.trim().toUpperCase();
    if (code.isEmpty) {
      isPromoError.value = true;
      promoFeedback.value = 'Enter a promo code such as AURELIA10.';
      return;
    }

    final rate = _repository.validatePromoCode(code);
    if (rate == null) {
      isPromoError.value = true;
      promoFeedback.value =
          'Code "$code" is invalid. Try AURELIA10, WINTER15, or ATELIER20.';
      return;
    }

    _store.applyPromo(code, rate);
    isPromoError.value = false;
    promoFeedback.value =
        'Promo $code applied (${(rate * 100).toInt()}% privilege savings).';
  }

  void removePromoCode() {
    _store.clearPromo();
    promoFeedback.value = '';
    isPromoError.value = false;
    promoController.clear();
  }

  void openProductDetails(ProductModel product) {
    Get.toNamed<void>(AppRoutes.productDetails, arguments: product);
  }

  void exploreCollection() {
    Get.offNamed<void>(AppRoutes.home);
  }

  void confirmCheckoutOrder() {
    if (items.isEmpty) return;
    Get.toNamed<void>(AppRoutes.checkout);
  }

  void _syncViewState() {
    viewState.value = items.isEmpty ? ViewState.empty : ViewState.data;
  }

  @override
  void onClose() {
    promoController.dispose();
    promoFocusNode.dispose();
    super.onClose();
  }
}
