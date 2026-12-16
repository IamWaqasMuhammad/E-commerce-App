import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/features/settings/controller/settings_controller.dart';
import 'package:e_commerce_app/features/settings/repository/settings_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [SettingsRepository] and [SettingsController] for the settings route.
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AtelierStoreService>()) {
      Get.lazyPut<AtelierStoreService>(
        () => AtelierStoreService(),
        fenix: true,
      );
    }
    Get.lazyPut<SettingsRepository>(
      () => SettingsRepository(Get.find<AtelierStoreService>()),
    );
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        Get.find<SettingsRepository>(),
        Get.find<AtelierStoreService>(),
      ),
    );
  }
}
