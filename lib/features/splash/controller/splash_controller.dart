import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:get/get.dart';

/// Manages splash initialization and routes to Home, Login, or Onboarding based on session & onboarding state.
class SplashController extends GetxController {
  SplashController(this._authRepository, this._storageService);

  final AuthRepository _authRepository;
  final StorageService _storageService;

  final RxString statusText = 'INITIALIZING ATELIER'.obs;
  final RxBool isReady = false.obs;

  Timer? _statusTimer;
  Timer? _navigationTimer;

  @override
  void onInit() {
    super.onInit();
    _startSplashSequence();
  }

  void _startSplashSequence() {
    _statusTimer = Timer(const Duration(milliseconds: 900), () {
      statusText.value = 'CURATING ARCHIVE';
    });

    _navigationTimer = Timer(const Duration(milliseconds: 2200), () async {
      await _resolveInitialDestination();
    });
  }

  Future<void> _resolveInitialDestination() async {
    isReady.value = true;

    if (_authRepository.hasActiveSession()) {
      _authRepository.syncActiveUserToStore();
      Get.offAllNamed<void>(AppRoutes.home);
      return;
    }

    final completedOnboarding = await _storageService.hasCompletedOnboarding();
    if (completedOnboarding) {
      Get.offAllNamed<void>(AppRoutes.login);
      return;
    }

    Get.offAllNamed<void>(AppRoutes.onboarding);
  }

  @override
  void onClose() {
    _statusTimer?.cancel();
    _navigationTimer?.cancel();
    super.onClose();
  }
}
