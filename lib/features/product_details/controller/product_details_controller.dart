import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/cart/repository/cart_repository.dart';
import 'package:e_commerce_app/features/product_details/repository/product_details_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages garment variant selection, gallery pagination, wishlist sync, and bag actions.
class ProductDetailsController extends GetxController {
  ProductDetailsController(
    this._repository,
    this._wishlistRepository,
    this._store,
  );

  final ProductDetailsRepository _repository;
  final WishlistRepository _wishlistRepository;
  final AppStoreService _store;

  final PageController galleryController = PageController();

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final Rxn<ProductModel> product = Rxn<ProductModel>();
  final RxList<String> galleryImages = <String>[].obs;
  final RxList<String> colorOptions = <String>[].obs;
  final RxList<ProductModel> relatedProducts = <ProductModel>[].obs;

  final RxInt currentImageIndex = 0.obs;
  final RxString selectedSize = ''.obs;
  final RxString selectedColor = ''.obs;
  final RxInt quantity = 1.obs;

  int get cartBadgeCount => _store.cartTotalQuantity;
  String formatPrice(double amount) => _store.formatPrice(amount);
  String get freeShippingThresholdLabel =>
      formatPrice(CartRepository.freeShippingThreshold);

  bool isProductWishlisted(int productId) => _store.isWishlisted(productId);

  @override
  void onInit() {
    super.onInit();
    loadProduct(Get.arguments);
  }

  Future<void> loadProduct(Object? arguments) async {
    viewState.value = ViewState.loading;
    try {
      final loaded = await _repository.fetchProduct(arguments);
      await _applyProduct(loaded);
      viewState.value = ViewState.data;
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  Future<void> _applyProduct(ProductModel item) async {
    product.value = item;
    galleryImages.assignAll(_repository.buildGalleryImages(item));
    colorOptions.assignAll(_repository.buildColorOptions(item));
    currentImageIndex.value = 0;
    selectedSize.value = item.sizes.isNotEmpty ? item.sizes.first : 'One Size';
    selectedColor.value = colorOptions.isNotEmpty
        ? colorOptions.first
        : 'Default';
    quantity.value = 1;
    if (galleryController.hasClients) {
      galleryController.jumpToPage(0);
    }
    relatedProducts.assignAll(await _repository.fetchRelatedProducts(item));
  }

  void retryLoad() {
    loadProduct(Get.arguments);
  }

  void onGalleryPageChanged(int index) {
    currentImageIndex.value = index;
  }

  void selectSize(String size) {
    selectedSize.value = size;
  }

  void selectColor(String color) {
    selectedColor.value = color;
  }

  void incrementQuantity() {
    if (quantity.value < 10) {
      quantity.value++;
    }
  }

  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  Future<void> toggleWishlist([ProductModel? target]) async {
    final item = target ?? product.value;
    if (item == null) return;
    final bool added;
    try {
      added = await _wishlistRepository.toggle(item);
    } catch (_) {
      FeedbackHelper.showError(
        'Wishlist Unavailable',
        'Could not save your change. Please try again.',
      );
      return;
    }
    FeedbackHelper.showInfo(
      added ? 'Saved to Wishlist' : 'Removed from Wishlist',
      added
          ? '${item.title} added to your wishlist.'
          : '${item.title} removed from saved items.',
    );
  }

  void addCurrentToBag() {
    final item = product.value;
    if (item == null) return;
    _store.addToCart(
      item,
      size: selectedSize.value,
      color: selectedColor.value,
      quantity: quantity.value,
    );
    FeedbackHelper.showSuccess(
      'Added to Bag',
      '${item.title} (${selectedSize.value}) × ${quantity.value} added.',
    );
  }

  void addRelatedToBag(ProductModel related) {
    _store.addToCart(related);
    FeedbackHelper.showSuccess(
      'Added to Bag',
      '${related.title} (${formatPrice(related.price)}) added.',
    );
  }

  void buyNow() {
    final item = product.value;
    if (item == null) return;
    _store.addToCart(
      item,
      size: selectedSize.value,
      color: selectedColor.value,
      quantity: quantity.value,
    );
    Get.toNamed<void>(AppRoutes.checkout);
  }

  void openBag() {
    Get.toNamed<void>(AppRoutes.cart);
  }

  void selectRelatedProduct(ProductModel related) {
    _applyProduct(related);
  }

  void openSizeGuide() {
    FeedbackHelper.showCustomDialog(
      eyebrow: 'SIZE & FIT',
      title: 'Size Guide',
      icon: Icons.straighten_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tailored French / European sizing with relaxed drape.',
            style: AppTextStyles.regular14,
          ),
          const SizedBox(height: 12),
          const _SizeGuideRow(
            size: 'XS / 34',
            measure: 'Bust 82 · Waist 64 cm',
          ),
          const SizedBox(height: 6),
          const _SizeGuideRow(size: 'S / 36', measure: 'Bust 86 · Waist 68 cm'),
          const SizedBox(height: 6),
          const _SizeGuideRow(size: 'M / 38', measure: 'Bust 90 · Waist 72 cm'),
          const SizedBox(height: 6),
          const _SizeGuideRow(size: 'L / 40', measure: 'Bust 96 · Waist 78 cm'),
          const SizedBox(height: 6),
          const _SizeGuideRow(
            size: 'XL / 42',
            measure: 'Bust 102 · Waist 84 cm',
          ),
        ],
      ),
      actions: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => Get.back<void>(),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('CLOSE'),
          ),
        ),
      ],
    );
  }

  @override
  void onClose() {
    galleryController.dispose();
    super.onClose();
  }
}

class _SizeGuideRow extends StatelessWidget {
  const _SizeGuideRow({required this.size, required this.measure});

  final String size;
  final String measure;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(size, style: AppTextStyles.semiBold14),
        Text(measure, style: AppTextStyles.regular12),
      ],
    );
  }
}
