import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:get/get.dart';

void registerWishlistRepository({bool connected = false}) {
  if (Get.isRegistered<WishlistRepository>()) return;
  Get.lazyPut<WishlistRepository>(
    () => connected
        ? WishlistRepository.connected(AppStoreService.to)
        : WishlistRepository(AppStoreService.to),
    fenix: true,
  );
}
