import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/features/wishlists/controller/wishlist_controller.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:e_commerce_app/features/wishlists/binding/wishlist_dependencies.dart';
import 'package:get/get.dart';

/// Lazily registers [WishlistRepository] and [WishlistController] for the wishlist route.
class WishlistBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppStoreService>()) {
      Get.lazyPut<AppStoreService>(() => AppStoreService(), fenix: true);
    }
    registerWishlistRepository();
    Get.lazyPut<WishlistController>(
      () => WishlistController(
        Get.find<WishlistRepository>(),
        Get.find<AppStoreService>(),
      ),
    );
  }
}
