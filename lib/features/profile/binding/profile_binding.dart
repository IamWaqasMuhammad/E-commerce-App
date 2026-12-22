import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:e_commerce_app/features/profile/controller/profile_controller.dart';
import 'package:e_commerce_app/features/profile/repository/profile_repository.dart';
import 'package:get/get.dart';

/// Lazily registers [ProfileRepository] and [ProfileController] for the profile route.
class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppStoreService>()) {
      Get.lazyPut<AppStoreService>(() => AppStoreService(), fenix: true);
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => SupabaseAuthRepository(Get.find<AppStoreService>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<ProfileRepository>()) {
      Get.lazyPut<ProfileRepository>(
        () => ProfileRepository(
          Get.find<AppStoreService>(),
          Get.find<AuthRepository>(),
        ),
      );
    }
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        Get.find<ProfileRepository>(),
        Get.find<AppStoreService>(),
      ),
    );
  }
}
