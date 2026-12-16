import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';

/// Encapsulates shopping bag operations, promo validation, and order placement.
class CartRepository {
  CartRepository(this._store);

  final AtelierStoreService _store;

  static const double freeShippingThreshold = 350.0;
  static const double standardShippingFee = 25.0;

  static const Map<String, double> promoRates = <String, double>{
    'AURELIA10': 0.10,
    'WINTER15': 0.15,
    'ATELIER20': 0.20,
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

  void saveForLater(CartItemModel item) {
    if (!_store.isWishlisted(item.product.id)) {
      _store.toggleWishlist(item.product);
    }
    _store.removeCartItem(item);
  }

  OrderModel placeCodOrder({required double total, required int itemCount}) {
    final order = _store.recordOrder(total: total, itemCount: itemCount);
    _store.clearCart();
    return order;
  }
}
