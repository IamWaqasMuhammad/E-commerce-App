import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/localization/app_translations.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/core/utils/theme/app_theme_bridge.dart';
import 'package:e_commerce_app/features/splash/repository/splash_repository.dart';
import 'package:e_commerce_app/features/splash/service/splash_startup_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Prepares the storefront and chooses its initial route.
class SplashController extends GetxController {
  SplashController(this._startup, this._store, this._storage);

  final SplashStartup _startup;
  final AppStoreService _store;
  final StorageService _storage;

  final RxString statusText = 'INITIALIZING'.obs;
  final RxnString errorMessage = RxnString();
  bool _starting = false;

  @override
  void onReady() {
    super.onReady();
    unawaited(start());
  }

  Future<void> start() async {
    if (_starting || isClosed) return;
    _starting = true;
    errorMessage.value = null;
    statusText.value = 'INITIALIZING';

    try {
      await _store.loadSavedPreferences(_storage);
      if (isClosed) return;
      AppThemeBridge.changeMode(_store.themeMode.value);
      final locale = AppTranslations.localeForLanguage(
        _store.selectedLanguage.value,
      );
      if (Get.locale != locale) await Get.updateLocale(locale);
      if (isClosed) return;

      final completedOnboarding = await _storage.hasCompletedOnboarding();
      if (isClosed) return;
      statusText.value = 'CONNECTING TO ZAYRA';
      final isSignedIn = await _startup.prepare();
      if (isClosed) return;

      if (isSignedIn) {
        Get.offAllNamed<void>(AppRoutes.home);
      } else {
        Get.offAllNamed<void>(
          completedOnboarding ? AppRoutes.login : AppRoutes.onboarding,
        );
      }
    } on SplashConnectionException {
      if (!isClosed) {
        errorMessage.value =
            'Could not connect to ZAYRA. Check your internet and try again.';
      }
    } catch (_) {
      debugPrint('ZAYRA startup could not be completed.');
      if (!isClosed) {
        errorMessage.value = 'ZAYRA could not start. Please try again.';
      }
    } finally {
      _starting = false;
    }
  }
}
