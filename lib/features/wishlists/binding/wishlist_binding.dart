import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/features/wishlists/controller/wishlist_controller.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [WishlistRepository] and [WishlistController] for the wishlist route.
class WishlistBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AtelierStoreService>()) {
      Get.lazyPut<AtelierStoreService>(
        () => AtelierStoreService(),
        fenix: true,
      );
    }
    Get.lazyPut<WishlistRepository>(
      () => WishlistRepository(Get.find<AtelierStoreService>()),
    );
    Get.lazyPut<WishlistController>(
      () => WishlistController(
        Get.find<WishlistRepository>(),
        Get.find<AtelierStoreService>(),
      ),
    );
  }
}
