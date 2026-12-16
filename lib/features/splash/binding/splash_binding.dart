import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:e_commerce_app/features/splash/controller/splash_controller.dart';
import 'package:get/get.dart';

/// Lazily registers [SplashController] and auth/storage dependencies for splash routing.
class SplashBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppStoreService>()) {
      Get.lazyPut<AppStoreService>(() => AppStoreService(), fenix: true);
    }
    if (!Get.isRegistered<StorageService>()) {
      Get.lazyPut<StorageService>(() => StorageService(), fenix: true);
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => SupabaseAuthRepository(Get.find<AppStoreService>()),
        fenix: true,
      );
    }
    Get.lazyPut<SplashController>(
      () => SplashController(
        Get.find<AuthRepository>(),
        Get.find<StorageService>(),
      ),
    );
  }
}
