import 'dart:convert';

import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists onboarding completion, remembered login email, theme, and app preferences.
class StorageService extends GetxService {
  StorageService({this.useMemoryOnly = false});

  static StorageService get to {
    if (Get.isRegistered<StorageService>()) {
      return Get.find<StorageService>();
    }
    return Get.put<StorageService>(StorageService(), permanent: true);
  }

  final bool useMemoryOnly;
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyRememberMe = 'remember_me';
  static const String _keySavedEmail = 'saved_email';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyLanguage = 'selected_language';
  static const String _keyCurrency = 'selected_currency';
  static const String _keyInAppNotifications = 'in_app_notifications';

  final Map<String, Object> _memoryFallback = <String, Object>{};
  SharedPreferences? _prefs;

  Future<List<CartItemModel>> getCart(String userId) async {
    final key = 'shopping_cart_$userId';
    final prefs = await _getPrefs();
    final raw = prefs?.getString(key) ?? _memoryFallback[key] as String?;
    if (raw == null) return [];
    try {
      final rows = jsonDecode(raw);
      if (rows is! List) return [];
      final items = <CartItemModel>[];
      for (final row in rows.whereType<Map<String, dynamic>>()) {
        try {
          final item = CartItemModel.fromJson(row);
          if (item.product.id > 0 && item.quantity > 0) items.add(item);
        } on TypeError {
          // Keep readable items if one saved entry is malformed.
        }
      }
      return items;
    } on FormatException {
      return [];
    }
  }

  Future<void> saveCart(String userId, List<CartItemModel> items) async {
    final key = 'shopping_cart_$userId';
    final value = jsonEncode(items.map((item) => item.toJson()).toList());
    _memoryFallback[key] = value;
    final prefs = await _getPrefs();
    if (prefs != null && !await prefs.setString(key, value)) {
      throw StateError('Could not save the shopping cart.');
    }
  }

  Future<bool> getInAppNotifications() async {
    final prefs = await _getPrefs();
    return prefs?.getBool(_keyInAppNotifications) ??
        (_memoryFallback[_keyInAppNotifications] as bool?) ??
        true;
  }

  Future<void> setInAppNotifications(bool enabled) async {
    _memoryFallback[_keyInAppNotifications] = enabled;
    final prefs = await _getPrefs();
    await prefs?.setBool(_keyInAppNotifications, enabled);
  }

  Future<SharedPreferences?> _getPrefs() async {
    if (useMemoryOnly) return null;
    if (_prefs != null) return _prefs;
    try {
      _prefs = await SharedPreferences.getInstance();
      return _prefs;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await _getPrefs();
    if (prefs != null) {
      return prefs.getBool(_keyOnboardingCompleted) ?? false;
    }
    return (_memoryFallback[_keyOnboardingCompleted] as bool?) ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    _memoryFallback[_keyOnboardingCompleted] = value;
    final prefs = await _getPrefs();
    await prefs?.setBool(_keyOnboardingCompleted, value);
  }

  Future<bool> getRememberMe() async {
    final prefs = await _getPrefs();
    if (prefs != null) {
      return prefs.getBool(_keyRememberMe) ?? true;
    }
    return (_memoryFallback[_keyRememberMe] as bool?) ?? true;
  }

  Future<String?> getSavedEmail() async {
    final prefs = await _getPrefs();
    if (prefs != null) {
      return prefs.getString(_keySavedEmail);
    }
    return _memoryFallback[_keySavedEmail] as String?;
  }

  Future<void> saveLoginPreference({
    required bool rememberMe,
    required String email,
  }) async {
    _memoryFallback[_keyRememberMe] = rememberMe;
    final prefs = await _getPrefs();
    await prefs?.setBool(_keyRememberMe, rememberMe);

    if (rememberMe && email.trim().isNotEmpty) {
      final cleaned = email.trim();
      _memoryFallback[_keySavedEmail] = cleaned;
      await prefs?.setString(_keySavedEmail, cleaned);
    } else {
      _memoryFallback.remove(_keySavedEmail);
      await prefs?.remove(_keySavedEmail);
    }
  }

  Future<ThemeMode> getThemeMode() async {
    final prefs = await _getPrefs();
    final raw = prefs != null
        ? prefs.getString(_keyThemeMode)
        : _memoryFallback[_keyThemeMode] as String?;
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    _memoryFallback[_keyThemeMode] = value;
    final prefs = await _getPrefs();
    await prefs?.setString(_keyThemeMode, value);
  }

  Future<String?> getSelectedLanguage() async {
    final prefs = await _getPrefs();
    if (prefs != null) {
      return prefs.getString(_keyLanguage);
    }
    return _memoryFallback[_keyLanguage] as String?;
  }

  Future<void> setSelectedLanguage(String language) async {
    _memoryFallback[_keyLanguage] = language;
    final prefs = await _getPrefs();
    await prefs?.setString(_keyLanguage, language);
  }

  Future<String?> getSelectedCurrency() async {
    final prefs = await _getPrefs();
    if (prefs != null) {
      return prefs.getString(_keyCurrency);
    }
    return _memoryFallback[_keyCurrency] as String?;
  }

  Future<void> setSelectedCurrency(String currency) async {
    _memoryFallback[_keyCurrency] = currency;
    final prefs = await _getPrefs();
    await prefs?.setString(_keyCurrency, currency);
  }
}
