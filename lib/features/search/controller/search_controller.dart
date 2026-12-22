import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/repositories/product_repository.dart';
import 'package:e_commerce_app/core/services/api_service.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages debounced product search & filtering via `GET /products?gender=...&type=...&search=...`.
class ProductSearchController extends GetxController {
  ProductSearchController(this._productRepository, this._wishlistRepository);

  final ProductRepository _productRepository;
  final WishlistRepository _wishlistRepository;
  final AppStoreService _store = AppStoreService.to;

  String formatPrice(double amount) => _store.formatPrice(amount);

  final TextEditingController searchTextController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  static const List<String> genderFilters = <String>[
    'all',
    'women',
    'men',
    'kids',
  ];
  static const List<String> typeFilters = <String>[
    'all',
    'shirt',
    'dress',
    'pant',
    'footwear',
    'accessories',
  ];

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxString query = ''.obs;
  final RxString selectedGender = 'all'.obs;
  final RxString selectedType = 'all'.obs;
  final RxList<ProductModel> results = <ProductModel>[].obs;
  RxList<String> get recentSearches => _store.recentSearches;
  final RxString errorMessage =
      'Could not retrieve search results. Please try again.'.obs;

  Timer? _debounceTimer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      final genderArg = (args['gender'] as String?)?.trim().toLowerCase();
      final typeArg = (args['type'] as String?)?.trim().toLowerCase();
      final searchArg = (args['search'] as String?)?.trim() ?? '';

      if (genderArg != null && genderArg.isNotEmpty) {
        selectedGender.value = genderArg;
      }
      if (typeArg != null && typeArg.isNotEmpty) {
        selectedType.value = typeArg;
      }
      searchTextController.text = searchArg;
      query.value = searchArg;
      _fetchProducts();
      return;
    }

    final initialArg = args is String ? args.trim() : '';
    searchTextController.text = initialArg;
    query.value = initialArg;
    _fetchProducts();
  }

  void onQueryChanged(String value) {
    final trimmed = value.trim();
    query.value = trimmed;

    _debounceTimer?.cancel();
    viewState.value = ViewState.loading;

    _debounceTimer = Timer(const Duration(milliseconds: 220), _fetchProducts);
  }

  void selectGender(String gender) {
    selectedGender.value = gender;
    _debounceTimer?.cancel();
    _fetchProducts();
  }

  void selectType(String type) {
    selectedType.value = type;
    _debounceTimer?.cancel();
    _fetchProducts();
  }

  void applyQuery(String term) {
    final trimmed = term.trim();
    searchTextController.text = trimmed;
    searchTextController.selection = TextSelection.fromPosition(
      TextPosition(offset: trimmed.length),
    );
    query.value = trimmed;
    _addRecentSearch(trimmed);
    _debounceTimer?.cancel();
    _fetchProducts();
  }

  void submitSearch(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _addRecentSearch(trimmed);
    _debounceTimer?.cancel();
    _fetchProducts();
  }

  void clearQuery() {
    _debounceTimer?.cancel();
    searchTextController.clear();
    query.value = '';
    selectedGender.value = 'all';
    selectedType.value = 'all';
    _fetchProducts();
  }

  void retrySearch() {
    _debounceTimer?.cancel();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    viewState.value = ViewState.loading;

    final genderParam = selectedGender.value == 'all'
        ? null
        : selectedGender.value;
    final typeParam = selectedType.value == 'all' ? null : selectedType.value;
    final searchParam = query.value.trim().isEmpty ? null : query.value.trim();

    try {
      final response = await _productRepository.getProducts(
        gender: genderParam,
        type: typeParam,
        search: searchParam,
      );
      results.assignAll(response.data);
      viewState.value = results.isEmpty ? ViewState.empty : ViewState.data;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      viewState.value = ViewState.error;
    } catch (_) {
      errorMessage.value =
          'Could not retrieve search results. Please try again.';
      viewState.value = ViewState.error;
    }
  }

  void _addRecentSearch(String term) {
    if (term.isEmpty) return;
    recentSearches.removeWhere(
      (item) => item.toLowerCase() == term.toLowerCase(),
    );
    recentSearches.insert(0, term);
    if (recentSearches.length > 6) {
      recentSearches.removeLast();
    }
  }

  void removeRecentSearch(String term) {
    recentSearches.remove(term);
  }

  void clearAllRecentSearches() {
    recentSearches.clear();
  }

  bool isWishlisted(int productId) => _store.isWishlisted(productId);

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
    if (added) {
      FeedbackHelper.showSuccess(
        'Saved to Wishlist',
        '${product.title} added to your wishlist.',
      );
    }
  }

  void addToBag(ProductModel product) {
    _store.addToCart(product);
    FeedbackHelper.showSuccess(
      'Added to Bag',
      '${product.title} (${_store.formatPrice(product.price)}) added.',
    );
  }

  void openProductPreview(ProductModel product) {
    Get.toNamed<void>(AppRoutes.productDetails, arguments: product);
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchTextController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }
}
