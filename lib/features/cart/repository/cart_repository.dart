import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';

/// Encapsulates shopping bag operations, promo validation, and order placement.
class CartRepository {
  CartRepository(this._store, this._wishlistRepository);

  final AppStoreService _store;
  final WishlistRepository _wishlistRepository;

  static const double freeShippingThreshold = 350.0;
  static const double standardShippingFee = 25.0;

  static const Map<String, double> promoRates = <String, double>{
    'ZAYRA10': 0.10,
    'WELCOME15': 0.15,
    'STYLE20': 0.20,
  };

  Future<List<CartItemModel>> fetchCartItems() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _store.cartItems.toList();
  }

  double? validatePromoCode(String code) {
    return promoRates[code.trim().toUpperCase()];
  }

  void incrementItem(CartItemModel item) => _store.incrementCartItem(item);

  void decrementItem(CartItemModel item) => _store.decrementCartItem(item);

  void updateSize(CartItemModel item, String newSize) =>
      _store.updateCartItemSize(item, newSize);

  void removeItem(CartItemModel item) => _store.removeCartItem(item);

  Future<void> saveForLater(CartItemModel item) async {
    final account = _store.userProfile.value.id;
    await _wishlistRepository.save(item.product);
    if (_store.userProfile.value.id == account) _store.removeCartItem(item);
  }

  OrderModel placeCodOrder({required double total, required int itemCount}) {
    final order = _store.recordOrder(total: total, itemCount: itemCount);
    _store.clearCart();
    return order;
  }
}
