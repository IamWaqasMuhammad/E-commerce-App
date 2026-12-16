import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/features/cart/repository/cart_repository.dart';

/// Encapsulates checkout preparation, shipping calculation, and COD order placement.
class CheckoutRepository {
  CheckoutRepository(this._store);

  final AtelierStoreService _store;

  static const double expressCourierSurcharge = 18.0;

  Future<List<CartItemModel>> loadCheckoutItems() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return _store.cartItems.toList();
  }

  double calculateStandardShipping(double subtotal) {
    if (subtotal <= 0) return 0;
    return subtotal >= CartRepository.freeShippingThreshold
        ? 0
        : CartRepository.standardShippingFee;
  }

  Future<OrderModel> submitOrder({
    required double total,
    required int itemCount,
    required String shippingAddress,
    required String paymentMethod,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final order = _store.recordOrder(
      total: total,
      itemCount: itemCount,
      shippingAddress: shippingAddress,
      paymentMethod: paymentMethod,
    );
    _store.clearCart();
    _store.clearPromo();
    return order;
  }
}
