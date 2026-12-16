import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/features/checkout/controller/checkout_controller.dart';
import 'package:e_commerce_app/features/checkout/repository/checkout_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [CheckoutRepository] and [CheckoutController].
class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AtelierStoreService>()) {
      Get.lazyPut<AtelierStoreService>(
        () => AtelierStoreService(),
        fenix: true,
      );
    }
    Get.lazyPut<CheckoutRepository>(
      () => CheckoutRepository(Get.find<AtelierStoreService>()),
    );
    Get.lazyPut<CheckoutController>(
      () => CheckoutController(
        Get.find<CheckoutRepository>(),
        Get.find<AtelierStoreService>(),
      ),
    );
  }
}
