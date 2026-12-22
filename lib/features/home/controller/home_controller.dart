import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/repositories/product_repository.dart';
import 'package:e_commerce_app/core/services/api_service.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:get/get.dart';

/// Manages Home feed state fetched from `/products`, category chip filtering, and wishlist/bag sync.
class HomeController extends GetxController {
  HomeController(this._productRepository, this._wishlistRepository);

  final ProductRepository _productRepository;
  final WishlistRepository _wishlistRepository;
  final AppStoreService _store = AppStoreService.to;

  String formatPrice(double amount) => _store.formatPrice(amount);

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxString selectedChip = 'ALL'.obs;
  final RxList<ProductModel> allProducts = <ProductModel>[].obs;
  final RxInt cartCount = 0.obs;
  final RxString errorMessage =
      'We could not refresh the catalog right now. Please try again.'.obs;

  Worker? _cartWorker;

  @override
  void onInit() {
    super.onInit();
    cartCount.value = _store.cartTotalQuantity;
    _cartWorker = ever<List<dynamic>>(
      _store.cartItems,
      (_) => cartCount.value = _store.cartTotalQuantity,
    );
    loadHomeFeed();
  }

  Future<void> loadHomeFeed() async {
    viewState.value = ViewState.loading;

    try {
      final response = await _productRepository.getProducts();
      allProducts.assignAll(response.data);
      viewState.value = allProducts.isEmpty ? ViewState.empty : ViewState.data;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      viewState.value = ViewState.error;
    } catch (_) {
      errorMessage.value =
          'We could not refresh the catalog right now. Please try again.';
      viewState.value = ViewState.error;
    }
  }

  Future<void> refreshFeed() async {
    try {
      final response = await _productRepository.getProducts();
      allProducts.assignAll(response.data);
      viewState.value = allProducts.isEmpty ? ViewState.empty : ViewState.data;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      if (allProducts.isEmpty) {
        viewState.value = ViewState.error;
      } else {
        FeedbackHelper.showError('Refresh Failed', error.message);
      }
    }
  }

  void retryLoad() {
    loadHomeFeed();
  }

  void selectChip(String chip) {
    selectedChip.value = chip;
  }

  void resetChipFilter() {
    selectedChip.value = 'ALL';
  }

  List<String> get filterChips {
    if (allProducts.isEmpty) return CatalogConstants.homeFilterChips;
    final tags = <String>{'ALL'};
    final hasNewIn = allProducts.any(
      (p) => p.collectionTag == 'NEW IN' || p.badge == 'NEW IN',
    );
    if (hasNewIn) tags.add('NEW IN');
    for (final product in allProducts) {
      final tag = product.collectionTag.trim().toUpperCase();
      if (tag.isNotEmpty && tag != 'ALL') {
        tags.add(tag);
      }
    }
    return tags.toList();
  }

  List<ProductModel> get newArrivals {
    final chip = selectedChip.value;
    if (chip == 'ALL') {
      return allProducts.take(4).toList();
    }
    return allProducts.where((product) {
      if (chip == 'NEW IN') {
        return product.collectionTag == 'NEW IN' || product.badge == 'NEW IN';
      }
      return product.collectionTag.toUpperCase() == chip ||
          product.productType.toUpperCase() == chip;
    }).toList();
  }

  List<ProductModel> get trendingProducts {
    final explicit = allProducts
        .where((product) => product.isTrending)
        .toList();
    if (explicit.isNotEmpty) return explicit;
    final topRated = allProducts.where((p) => p.rating >= 4.5).take(4).toList();
    if (topRated.isNotEmpty) return topRated;
    return allProducts.skip(4).take(4).toList();
  }

  bool isWishlisted(int productId) => _store.isWishlisted(productId);

  String get greetingName => _store.firstName;

  Future<void> toggleWishlist(ProductModel product) async {
    final bool added;
    try {
      added = await _wishlistRepository.toggle(product);
    } catch (_) {
      FeedbackHelper.showError(
        'Wishlist Unavailable',
        'Could not save your change. Please try again.',
      );
      return;
    }
    if (!added) {
      FeedbackHelper.showInfo(
        'Wishlist Updated',
        'Removed ${product.title} from saved items.',
      );
    } else {
      FeedbackHelper.showSuccess(
        'Saved to Wishlist',
        '${product.title} added to your wishlist.',
      );
    }
  }

  void addToBag(ProductModel product) {
    _store.addToCart(product);
    cartCount.value = _store.cartTotalQuantity;
    FeedbackHelper.showSuccess(
      'Added to Bag',
      '${product.title} (${_store.formatPrice(product.price)}) added.',
    );
  }

  void openProductPreview(ProductModel product) {
    Get.toNamed<void>(AppRoutes.productDetails, arguments: product);
  }

  void openSearch() {
    Get.toNamed<void>(AppRoutes.search);
  }

  void openCategories() {
    Get.offNamed<void>(AppRoutes.categories);
  }

  void bookFittingConsultation() {
    FeedbackHelper.showInfo(
      'Size & Fit Help',
      'Contact support for quick garment sizing and measurement guidance.',
    );
  }

  @override
  void onClose() {
    _cartWorker?.dispose();
    super.onClose();
  }
}
