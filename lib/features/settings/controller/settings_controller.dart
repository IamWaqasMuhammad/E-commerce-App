import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/constants/display_currency.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/settings/repository/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages theme selection, notification toggles, regional preferences, and security settings.
class SettingsController extends GetxController {
  SettingsController(this._repository, this._store);

  final SettingsRepository _repository;
  final AppStoreService _store;

  static const List<String> languages = <String>[
    'English',
    'Français',
    'Italiano',
    'Urdu',
  ];

  final Rx<ViewState> viewState = ViewState.loading.obs;

  Rx<ThemeMode> get themeMode => _store.themeMode;
  RxBool get inAppNotifications => _store.inAppNotifications;
  RxBool get orderUpdates => _store.orderUpdates;
  RxBool get privateSalesAlerts => _store.privateSalesAlerts;
  RxBool get editorialNewsletter => _store.editorialNewsletter;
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

  void toggleInAppNotifications(bool value) {
    _repository.setInAppNotifications(value);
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

  void openCurrencyPicker() {
    FeedbackHelper.showOptionPickerDialog(
      eyebrow: 'regional_currency'.tr,
      title: 'display_currency'.tr,
      icon: Icons.payments_outlined,
      options: DisplayCurrency.options,
      currentValue: selectedCurrency.value,
      onSelected: _store.setCurrency,
    );
  }

  void openLanguagePicker() {
    FeedbackHelper.showOptionPickerDialog(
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
    _repository.clearCache();
    FeedbackHelper.showInfo(
      'Cache Cleared',
      'Cached images and recent searches have been cleared.',
    );
  }

  void resetToDefaults() {
    _repository.resetDefaults();
    FeedbackHelper.showSuccess(
      'Preferences Reset',
      'All Zayra settings restored to default values.',
    );
  }
}
