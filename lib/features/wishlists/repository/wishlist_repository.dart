import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';

/// Encapsulates wishlist persistence and catalog synchronization.
class WishlistRepository {
  WishlistRepository(this._store);

  final AtelierStoreService _store;

  Future<List<ProductModel>> fetchWishlist() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _store.wishlistItems.toList();
  }

  void removeItem(int productId) {
    _store.removeFromWishlist(productId);
  }

  void moveToBag(ProductModel product) {
    _store.addToCart(product);
    _store.removeFromWishlist(product.id);
  }

  void moveAllToBag(List<ProductModel> products) {
    for (final product in List<ProductModel>.from(products)) {
      _store.addToCart(product);
      _store.removeFromWishlist(product.id);
    }
  }

  void clearAll() {
    _store.clearWishlist();
  }
}
