import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:e_commerce_app/features/auth/views/forgot_password/controller/forgot_password_controller.dart';
import 'package:e_commerce_app/features/auth/views/login/controller/login_controller.dart';
import 'package:e_commerce_app/features/auth/views/register/controller/register_controller.dart';
import 'package:get/get.dart';

void _ensureAuthDependencies() {
  if (!Get.isRegistered<AtelierStoreService>()) {
    Get.lazyPut<AtelierStoreService>(() => AtelierStoreService(), fenix: true);
  }
  if (!Get.isRegistered<StorageService>()) {
    Get.lazyPut<StorageService>(() => StorageService(), fenix: true);
  }
  if (!Get.isRegistered<AuthRepository>()) {
    Get.lazyPut<AuthRepository>(
      () => SupabaseAuthRepository(Get.find<AtelierStoreService>()),
      fenix: true,
    );
  }
}

/// Lazily registers [LoginController] for the login route.
class LoginBinding extends Bindings {
  @override
  void dependencies() {
    _ensureAuthDependencies();
    Get.lazyPut<LoginController>(
      () => LoginController(
        Get.find<AuthRepository>(),
        Get.find<StorageService>(),
      ),
    );
  }
}

/// Lazily registers [RegisterController] for the registration route.
class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    _ensureAuthDependencies();
    Get.lazyPut<RegisterController>(
      () => RegisterController(Get.find<AuthRepository>()),
    );
  }
}

/// Lazily registers [ForgotPasswordController] for the forgot-password route.
class ForgotPasswordBinding extends Bindings {
  @override
  void dependencies() {
    _ensureAuthDependencies();
    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(Get.find<AuthRepository>()),
    );
  }
}
