import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/features/onboarding/controller/onboarding_controller.dart';
import 'package:get/get.dart';

/// Lazily registers [StorageService] and [OnboardingController] for the onboarding route.
class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<StorageService>()) {
      Get.lazyPut<StorageService>(() => StorageService(), fenix: true);
    }
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(Get.find<StorageService>()),
    );
  }
}
