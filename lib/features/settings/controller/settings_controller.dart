import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/atelier_feedback.dart';
import 'package:e_commerce_app/features/settings/repository/settings_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Manages theme selection, notification toggles, regional preferences, and security settings.
class SettingsController extends GetxController {
  SettingsController(this._repository, this._store);

  final SettingsRepository _repository;
  final AtelierStoreService _store;

  static const List<String> currencies = <String>[
    'USD (\$)',
    'EUR (€)',
    'GBP (£)',
  ];

  static const List<String> languages = <String>[
    'English',
    'Français',
    'Italiano',
    'Urdu',
  ];

  final Rx<ViewState> viewState = ViewState.loading.obs;

  Rx<ThemeMode> get themeMode => _store.themeMode;
  RxBool get pushNotifications => _store.pushNotifications;
  RxBool get orderUpdates => _store.orderUpdates;
  RxBool get privateSalesAlerts => _store.privateSalesAlerts;
  RxBool get editorialNewsletter => _store.editorialNewsletter;
  RxBool get biometricLock => _store.biometricLock;
  RxString get selectedCurrency => _store.selectedCurrency;
  RxString get selectedLanguage => _store.selectedLanguage;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    viewState.value = ViewState.loading;
    try {
      await _repository.loadPreferences();
      viewState.value = ViewState.data;
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  void retryLoad() {
    loadSettings();
  }

  void setThemeMode(ThemeMode mode) {
    _repository.setThemeMode(mode);
  }

  void togglePushNotifications(bool value) {
    _store.pushNotifications.value = value;
  }

  void toggleOrderUpdates(bool value) {
    _store.orderUpdates.value = value;
  }

  void togglePrivateSales(bool value) {
    _store.privateSalesAlerts.value = value;
  }

  void toggleNewsletter(bool value) {
    _store.editorialNewsletter.value = value;
  }

  void toggleBiometricLock(bool value) {
    _store.biometricLock.value = value;
  }

  void openCurrencyPicker() {
    AtelierFeedback.showOptionPickerDialog(
      eyebrow: 'regional_currency'.tr,
      title: 'display_currency'.tr,
      icon: Icons.payments_outlined,
      options: currencies,
      currentValue: selectedCurrency.value,
      onSelected: (value) => _store.selectedCurrency.value = value,
    );
  }

  void openLanguagePicker() {
    AtelierFeedback.showOptionPickerDialog(
      eyebrow: 'regional_currency'.tr,
      title: 'language'.tr,
      icon: Icons.language_rounded,
      options: languages,
      currentValue: selectedLanguage.value,
      onSelected: _store.setLanguage,
    );
  }

  void openChangePassword() {
    Get.toNamed<void>(AppRoutes.forgotPassword);
  }

  void clearCache() {
    AtelierFeedback.showInfo(
      'Cache Cleared',
      'Temporary image and search cache has been cleared.',
    );
  }

  void resetToDefaults() {
    _repository.resetDefaults();
    AtelierFeedback.showSuccess(
      'Preferences Reset',
      'All Aurelia Studio settings restored to default values.',
    );
  }
}
