import 'dart:async';

import 'package:e_commerce_app/core/constants/env_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashConnectionException implements Exception {
  const SplashConnectionException();
}

class SplashRepository {
  bool _initialized = false;

  Future<void> connect() async {
    if (!dotenv.isInitialized) await dotenv.load(fileName: '.env');

    final url = EnvConfig.supabaseUrl;
    final key = EnvConfig.supabasePublishableKey;
    // Check connectivity to the service needed to restore the session.
    final health = Uri.parse(url).resolve('/auth/v1/health');
    try {
      final response = await http
          .get(health, headers: {'apikey': key})
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        throw const SplashConnectionException();
      }
    } on http.ClientException {
      throw const SplashConnectionException();
    } on TimeoutException {
      throw const SplashConnectionException();
    }

    if (_initialized) return;
    await Supabase.initialize(url: url, publishableKey: key);
    _initialized = true;
  }
}
