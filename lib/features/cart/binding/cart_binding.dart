import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/features/cart/controller/cart_controller.dart';
import 'package:e_commerce_app/features/cart/repository/cart_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [CartRepository] and [CartController] for the cart route.
class CartBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppStoreService>()) {
      Get.lazyPut<AppStoreService>(() => AppStoreService(), fenix: true);
    }
    Get.lazyPut<CartRepository>(
      () => CartRepository(Get.find<AppStoreService>()),
    );
    Get.lazyPut<CartController>(
      () => CartController(
        Get.find<CartRepository>(),
        Get.find<AppStoreService>(),
      ),
    );
  }
}
