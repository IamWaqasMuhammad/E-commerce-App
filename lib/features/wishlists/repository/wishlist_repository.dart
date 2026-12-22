import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Synchronizes the signed-in customer's saved products with Supabase.
class WishlistRepository {
  WishlistRepository(this._store, {SupabaseClient? client}) : _client = client;

  factory WishlistRepository.connected(AppStoreService store) =>
      WishlistRepository(store, client: Supabase.instance.client);

  final AppStoreService _store;
  final SupabaseClient? _client;
  Future<void> _pending = Future<void>.value();
  int _sessionVersion = 0;

  void resetAccount() {
    _sessionVersion++;
    _store.clearWishlist();
  }

  Future<void> fetchWishlist() => _run((client, userId) async {
    if (client == null) return;
    final rows = await client
        .from('wishlist_items')
        .select('product')
        .eq('user_id', userId!)
        .order('created_at', ascending: false);
    _checkAccount(client, userId);
    _store.wishlistItems.assignAll(
        rows.map(
        (row) => ProductModel.fromJson(row['product'] as Map<String, dynamic>),
      ),
    );
  });

  Future<bool> toggle(ProductModel product) => _run((client, userId) async {
    if (_store.isWishlisted(product.id)) {
      await _delete(client, userId, [product.id]);
      _store.removeFromWishlist(product.id);
      return false;
    }
    await _save(client, userId, product);
    return true;
  });

  Future<void> save(ProductModel product) =>
      _run((client, userId) => _save(client, userId, product));

  Future<void> removeItem(int productId) => _run((client, userId) async {
    await _delete(client, userId, [productId]);
    _store.removeFromWishlist(productId);
  });

  Future<void> moveToBag(ProductModel product) => moveAllToBag([product]);

  Future<void> moveAllToBag(List<ProductModel> products) =>
      _run((client, userId) async {
        final saved = products.where((p) => _store.isWishlisted(p.id)).toList();
        if (saved.isEmpty) return;
        await _delete(client, userId, saved.map((p) => p.id).toList());
        for (final product in saved) {
          _store.addToCart(product);
          _store.removeFromWishlist(product.id);
        }
        await _store.pendingCartWrites;
      });

  Future<void> clearAll() => _run((client, userId) async {
    if (client != null) {
      await client.from('wishlist_items').delete().eq('user_id', userId!);
      _checkAccount(client, userId);
    }
    _store.clearWishlist();
  });

  Future<void> _save(
    SupabaseClient? client,
    String? userId,
    ProductModel product,
  ) async {
    if (client != null) {
      await client
          .from('wishlist_items')
          .upsert(
            {
              'user_id': userId,
              'product_id': product.id,
              'product': product.toJson(),
            },
            onConflict: 'user_id,product_id',
            ignoreDuplicates: true,
          );
      _checkAccount(client, userId);
    }
    if (!_store.isWishlisted(product.id)) _store.toggleWishlist(product);
  }

  Future<void> _delete(
    SupabaseClient? client,
    String? userId,
    List<int> ids,
  ) async {
    if (client == null) return;
    await client
        .from('wishlist_items')
        .delete()
        .eq('user_id', userId!)
        .inFilter('product_id', ids);
    _checkAccount(client, userId);
  }

  Future<T> _run<T>(Future<T> Function(SupabaseClient?, String?) action) {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    final version = _sessionVersion;
    final result = _pending.then((_) {
      if (version != _sessionVersion) throw StateError('The account changed.');
      if (client != null) _checkAccount(client, userId);
      return action(client, userId);
    });
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  void _checkAccount(SupabaseClient client, String? expectedId) {
    if (expectedId == null || client.auth.currentUser?.id != expectedId) {
      throw StateError('Sign in to access your saved products.');
    }
  }
}
