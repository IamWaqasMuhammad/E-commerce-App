import 'package:e_commerce_app/core/repositories/product_repository.dart';
import 'package:e_commerce_app/core/services/api_service.dart';
import 'package:e_commerce_app/features/search/controller/search_controller.dart';
import 'package:e_commerce_app/features/wishlists/binding/wishlist_dependencies.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [ApiService], [ProductRepository], and [ProductSearchController].
class SearchBinding extends Bindings {
  @override
  void dependencies() {
    registerWishlistRepository();
    if (!Get.isRegistered<ApiService>()) {
      Get.lazyPut<ApiService>(() => ApiService(), fenix: true);
    }
    if (!Get.isRegistered<ProductRepository>()) {
      Get.lazyPut<ProductRepository>(
        () => ApiProductRepository(Get.find<ApiService>()),
        fenix: true,
      );
    }
    Get.lazyPut<ProductSearchController>(
      () => ProductSearchController(
        Get.find<ProductRepository>(),
        Get.find<WishlistRepository>(),
      ),
    );
  }
}
