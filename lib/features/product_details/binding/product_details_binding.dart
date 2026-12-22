import 'package:e_commerce_app/core/repositories/product_repository.dart';
import 'package:e_commerce_app/core/services/api_service.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/features/product_details/controller/product_details_controller.dart';
import 'package:e_commerce_app/features/product_details/repository/product_details_repository.dart';
import 'package:e_commerce_app/features/wishlists/binding/wishlist_dependencies.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [ProductDetailsRepository], [ProductRepository], and [ProductDetailsController].
class ProductDetailsBinding extends Bindings {
  @override
  void dependencies() {
    registerWishlistRepository();
    if (!Get.isRegistered<AppStoreService>()) {
      Get.lazyPut<AppStoreService>(() => AppStoreService(), fenix: true);
    }
    if (!Get.isRegistered<ApiService>()) {
      Get.lazyPut<ApiService>(() => ApiService(), fenix: true);
    }
    if (!Get.isRegistered<ProductRepository>()) {
      Get.lazyPut<ProductRepository>(
        () => ApiProductRepository(Get.find<ApiService>()),
        fenix: true,
      );
    }
    Get.lazyPut<ProductDetailsRepository>(
      () => ProductDetailsRepository(Get.find<ProductRepository>()),
    );
    Get.lazyPut<ProductDetailsController>(
      () => ProductDetailsController(
        Get.find<ProductDetailsRepository>(),
        Get.find<WishlistRepository>(),
        Get.find<AppStoreService>(),
      ),
    );
  }
}
