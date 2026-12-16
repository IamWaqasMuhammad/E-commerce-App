import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/features/checkout/controller/checkout_controller.dart';
import 'package:e_commerce_app/features/checkout/repository/checkout_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [CheckoutRepository] and [CheckoutController].
class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppStoreService>()) {
      Get.lazyPut<AppStoreService>(() => AppStoreService(), fenix: true);
    }
    Get.lazyPut<CheckoutRepository>(
      () => CheckoutRepository(Get.find<AppStoreService>()),
    );
    Get.lazyPut<CheckoutController>(
      () => CheckoutController(
        Get.find<CheckoutRepository>(),
        Get.find<AppStoreService>(),
      ),
    );
  }
}
