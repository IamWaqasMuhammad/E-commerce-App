import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:get/get.dart';

/// Manages saved wishlist items, filter tabs, bag transfers, and 4-state UI.
class WishlistController extends GetxController {
  WishlistController(this._repository, this._store);

  final WishlistRepository _repository;
  final AppStoreService _store;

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

  RxList<ProductModel> get savedItems => _store.wishlistItems;
  int get cartBadgeCount => _store.cartTotalQuantity;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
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

  Future<void> removeItem(ProductModel product) async {
    if (!await _applyChange(() => _repository.removeItem(product.id))) return;
    FeedbackHelper.showInfo(
      'Removed from Wishlist',
      '${product.title} removed from saved items.',
    );
  }

  Future<void> moveToBag(ProductModel product) async {
    if (!await _applyChange(() => _repository.moveToBag(product))) return;
    FeedbackHelper.showSuccess(
      'Moved to Bag',
      '${product.title} added to your shopping bag.',
    );
  }

  Future<void> moveAllToBag() async {
    final items = filteredItems;
    if (items.isEmpty) return;
    if (!await _applyChange(() => _repository.moveAllToBag(items))) return;
    FeedbackHelper.showSuccess(
      'Bag Updated',
      '${items.length} saved items moved to your bag.',
    );
  }

  Future<void> clearWishlist() async {
    if (savedItems.isEmpty) return;
    if (!await _applyChange(() => _repository.clearAll())) return;
    FeedbackHelper.showInfo(
      'Wishlist Cleared',
      'All saved items have been removed.',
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

  Future<bool> _applyChange(Future<void> Function() change) async {
    try {
      await change();
      if (isClosed) return false;
      _syncViewState();
      return true;
    } catch (_) {
      if (!isClosed) {
        FeedbackHelper.showError(
          'Wishlist Unavailable',
          'Could not save your change. Please try again.',
        );
      }
      return false;
    }
  }

  void _syncViewState() {
    viewState.value = savedItems.isEmpty ? ViewState.empty : ViewState.data;
  }
}
