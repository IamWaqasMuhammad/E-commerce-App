import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists onboarding completion, remembered login email, and app preferences.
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

  final Map<String, Object> _memoryFallback = <String, Object>{};
  SharedPreferences? _prefs;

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
}
