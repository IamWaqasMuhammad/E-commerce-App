import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:flutter/material.dart';

/// Encapsulates app preferences, theme persistence, and cache reset actions.
class SettingsRepository {
  SettingsRepository(this._store);

  final AppStoreService _store;

  Future<void> loadPreferences() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  void setThemeMode(ThemeMode mode) => _store.setThemeMode(mode);

  void resetDefaults() => _store.resetSettingsToDefaults();
}
