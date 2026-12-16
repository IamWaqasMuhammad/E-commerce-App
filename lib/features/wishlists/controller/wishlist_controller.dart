import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/atelier_feedback.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:get/get.dart';

/// Manages saved wishlist pieces, filter tabs, bag transfers, and 4-state UI.
class WishlistController extends GetxController {
  WishlistController(this._repository, this._store);

  final WishlistRepository _repository;
  final AtelierStoreService _store;

  List<String> get filterChips {
    if (savedItems.isEmpty) return CatalogConstants.homeFilterChips;
    final tags = <String>{'ALL'};
    final hasNewIn = savedItems.any(
      (p) => p.collectionTag == 'NEW IN' || p.badge == 'NEW IN',
    );
    if (hasNewIn) tags.add('NEW IN');
    for (final product in savedItems) {
      final tag = product.collectionTag.trim().toUpperCase();
      if (tag.isNotEmpty && tag != 'ALL') {
        tags.add(tag);
      }
    }
    return tags.toList();
  }

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxString selectedFilter = 'ALL'.obs;

  Timer? _loadTimer;

  RxList<ProductModel> get savedItems => _store.wishlistItems;
  int get cartBadgeCount => _store.cartTotalQuantity;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    _loadTimer?.cancel();
    viewState.value = ViewState.loading;

    try {
      await _repository.fetchWishlist();
      _syncViewState();
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  Future<void> refreshWishlist() async {
    try {
      await _repository.fetchWishlist();
      _syncViewState();
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  void retryLoad() {
    loadWishlist();
  }

  void selectFilter(String filter) {
    selectedFilter.value = filter;
  }

  void resetFilter() {
    selectedFilter.value = 'ALL';
  }

  List<ProductModel> get filteredItems {
    final filter = selectedFilter.value;
    if (filter == 'ALL') return savedItems.toList();

    return savedItems.where((product) {
      if (filter == 'NEW IN') {
        return product.collectionTag == 'NEW IN' || product.badge == 'NEW IN';
      }
      return product.collectionTag.trim().toUpperCase() == filter;
    }).toList();
  }

  void removeItem(ProductModel product) {
    _repository.removeItem(product.id);
    _syncViewState();
    AtelierFeedback.showInfo(
      'Removed from Wishlist',
      '${product.title} removed from saved pieces.',
    );
  }

  void moveToBag(ProductModel product) {
    _repository.moveToBag(product);
    _syncViewState();
    AtelierFeedback.showSuccess(
      'Moved to Bag',
      '${product.title} added to your shopping bag.',
    );
  }

  void moveAllToBag() {
    final items = filteredItems;
    if (items.isEmpty) return;
    _repository.moveAllToBag(items);
    _syncViewState();
    AtelierFeedback.showSuccess(
      'Bag Updated',
      '${items.length} curated pieces moved to your bag.',
    );
  }

  void clearWishlist() {
    if (savedItems.isEmpty) return;
    _repository.clearAll();
    _syncViewState();
    AtelierFeedback.showInfo(
      'Wishlist Cleared',
      'All saved pieces have been removed.',
    );
  }

  void exploreCollection() {
    Get.offNamed<void>(AppRoutes.home);
  }

  void openSearch() {
    Get.toNamed<void>(AppRoutes.search);
  }

  void openProductDetails(ProductModel product) {
    Get.toNamed<void>(AppRoutes.productDetails, arguments: product);
  }

  void _syncViewState() {
    viewState.value = savedItems.isEmpty ? ViewState.empty : ViewState.data;
  }

  @override
  void onClose() {
    _loadTimer?.cancel();
    super.onClose();
  }
}
