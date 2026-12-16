import 'package:e_commerce_app/core/localization/app_translations.dart';
import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shared reactive storefront state synchronized across Home, Wishlist, Cart, Profile, and Settings.
class AppStoreService extends GetxService {
  static AppStoreService get to {
    if (Get.isRegistered<AppStoreService>()) {
      return Get.find<AppStoreService>();
    }
    return Get.put<AppStoreService>(AppStoreService(), permanent: true);
  }

  final RxList<ProductModel> wishlistItems = <ProductModel>[].obs;

  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;

  final Rx<UserModel> userProfile = const UserModel(
    id: '',
    name: 'Guest',
    email: '',
    phone: '',
    location: '',
    authProvider: 'email',
  ).obs;

  final RxList<OrderModel> orders = <OrderModel>[].obs;

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxBool pushNotifications = true.obs;
  final RxBool orderUpdates = true.obs;
  final RxBool privateSalesAlerts = true.obs;
  final RxBool editorialNewsletter = false.obs;
  final RxBool biometricLock = false.obs;
  final RxString selectedCurrency = 'USD (\$)'.obs;
  final RxString selectedLanguage = 'English'.obs;
  final RxString appliedPromoCode = ''.obs;
  final RxDouble promoDiscountRate = 0.0.obs;

  Future<void> loadSavedPreferences(StorageService storage) async {
    themeMode.value = await storage.getThemeMode();
    final savedLanguage = await storage.getSelectedLanguage();
    if (savedLanguage != null && savedLanguage.isNotEmpty) {
      selectedLanguage.value = savedLanguage;
    }
    final savedCurrency = await storage.getSelectedCurrency();
    if (savedCurrency != null && savedCurrency.isNotEmpty) {
      selectedCurrency.value = savedCurrency;
    }
  }

  String get firstName {
    final trimmed = userProfile.value.name.trim();
    if (trimmed.isEmpty) return 'Guest';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get currencySymbol {
    final currency = selectedCurrency.value;
    if (currency.startsWith('EUR')) return '€';
    if (currency.startsWith('GBP')) return '£';
    return '\$';
  }

  String formatPrice(double amount) =>
      '$currencySymbol${amount.toStringAsFixed(0)}';

  int get cartTotalQuantity =>
      cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  double get cartSubtotal =>
      cartItems.fold<double>(0, (sum, item) => sum + item.lineTotal);

  bool isWishlisted(int productId) =>
      wishlistItems.any((item) => item.id == productId);

  bool toggleWishlist(ProductModel product) {
    if (isWishlisted(product.id)) {
      wishlistItems.removeWhere((item) => item.id == product.id);
      return false;
    }
    wishlistItems.insert(0, product);
    return true;
  }

  void removeFromWishlist(int productId) {
    wishlistItems.removeWhere((item) => item.id == productId);
  }

  void clearWishlist() {
    wishlistItems.clear();
  }

  void addToCart(
    ProductModel product, {
    String? size,
    String? color,
    int quantity = 1,
  }) {
    final resolvedSize =
        size ?? (product.sizes.isNotEmpty ? product.sizes.first : 'M');
    final resolvedColor = color ?? _extractColorLabel(product);

    final index = cartItems.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedSize == resolvedSize &&
          item.selectedColor == resolvedColor,
    );

    if (index >= 0) {
      final existing = cartItems[index];
      cartItems[index] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
      return;
    }

    cartItems.insert(
      0,
      CartItemModel(
        product: product,
        selectedSize: resolvedSize,
        selectedColor: resolvedColor,
        quantity: quantity,
      ),
    );
  }

  void incrementCartItem(CartItemModel target) {
    final index = _findCartItemIndex(target);
    if (index < 0) return;
    final current = cartItems[index];
    cartItems[index] = current.copyWith(quantity: current.quantity + 1);
  }

  void decrementCartItem(CartItemModel target) {
    final index = _findCartItemIndex(target);
    if (index < 0) return;
    final current = cartItems[index];
    if (current.quantity <= 1) {
      cartItems.removeAt(index);
      return;
    }
    cartItems[index] = current.copyWith(quantity: current.quantity - 1);
  }

  void updateCartItemSize(CartItemModel target, String newSize) {
    final index = _findCartItemIndex(target);
    if (index < 0) return;
    cartItems[index] = cartItems[index].copyWith(selectedSize: newSize);
  }

  void removeCartItem(CartItemModel target) {
    final index = _findCartItemIndex(target);
    if (index < 0) return;
    cartItems.removeAt(index);
  }

  void applyPromo(String code, double rate) {
    appliedPromoCode.value = code;
    promoDiscountRate.value = rate;
  }

  void clearPromo() {
    appliedPromoCode.value = '';
    promoDiscountRate.value = 0.0;
  }

  void clearCart() {
    cartItems.clear();
  }

  OrderModel recordOrder({
    required double total,
    required int itemCount,
    String? shippingAddress,
    String paymentMethod = 'Cash on Delivery',
  }) {
    final orderNumber = 1001 + orders.length;
    final resolvedAddress =
        (shippingAddress != null && shippingAddress.trim().isNotEmpty)
        ? shippingAddress.trim()
        : userProfile.value.location;
    final newOrder = OrderModel(
      id: 'ZAY-${DateTime.now().year}-$orderNumber',
      dateLabel: 'Just now',
      status: 'Processing',
      total: total,
      itemCount: itemCount,
      shippingAddress: resolvedAddress,
      paymentMethod: paymentMethod,
    );
    orders.insert(0, newOrder);
    return newOrder;
  }

  void updateUserProfile({
    required String name,
    required String phone,
    required String location,
  }) {
    userProfile.value = userProfile.value.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      location: location.trim(),
    );
  }

  void setThemeMode(ThemeMode mode) {
    if (themeMode.value != mode) {
      themeMode.value = mode;
      Get.changeThemeMode(mode);
    }
    StorageService.to.setThemeMode(mode);
  }

  void setLanguage(String language) {
    final targetLocale = AppTranslations.localeForLanguage(language);
    if (selectedLanguage.value != language || Get.locale != targetLocale) {
      selectedLanguage.value = language;
      Get.locale = targetLocale;
      Get.appUpdate();
    }
    StorageService.to.setSelectedLanguage(language);
  }

  void setCurrency(String currency) {
    selectedCurrency.value = currency;
    StorageService.to.setSelectedCurrency(currency);
  }

  void resetSettingsToDefaults() {
    setThemeMode(ThemeMode.system);
    pushNotifications.value = true;
    orderUpdates.value = true;
    privateSalesAlerts.value = true;
    editorialNewsletter.value = false;
    biometricLock.value = false;
    setCurrency('USD (\$)');
    setLanguage('English');
  }

  int _findCartItemIndex(CartItemModel target) {
    return cartItems.indexWhere(
      (item) =>
          item.product.id == target.product.id &&
          item.selectedSize == target.selectedSize &&
          item.selectedColor == target.selectedColor,
    );
  }

  String _extractColorLabel(ProductModel product) {
    if (product.subtitle.contains('·')) {
      return product.subtitle.split('·').first.trim();
    }
    return 'Default';
  }
}
