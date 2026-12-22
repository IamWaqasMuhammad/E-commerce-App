import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:material_ui/material_ui.dart';

/// Encapsulates app preferences, theme persistence, and cache reset actions.
class SettingsRepository {
  SettingsRepository(this._store);

  final AppStoreService _store;

  Future<void> loadPreferences() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  void setThemeMode(ThemeMode mode) => _store.setThemeMode(mode);

  void setInAppNotifications(bool enabled) =>
      _store.setInAppNotifications(enabled);

  void clearCache() {
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clear();
    imageCache.clearLiveImages();
    _store.recentSearches.clear();
  }

  void resetDefaults() => _store.resetSettingsToDefaults();
}
