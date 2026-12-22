import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/features/splash/controller/splash_controller.dart';
import 'package:e_commerce_app/features/splash/repository/splash_repository.dart';
import 'package:e_commerce_app/features/splash/service/splash_startup_service.dart';
import 'package:get/get.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<SplashStartup>()) {
      Get.lazyPut<SplashStartup>(
        () => SplashStartupService(
          SplashRepository(),
          AppStoreService.to,
          StorageService.to,
        ),
      );
    }
    Get.lazyPut<SplashController>(
      () => SplashController(
        Get.find<SplashStartup>(),
        AppStoreService.to,
        StorageService.to,
      ),
    );
  }
}
