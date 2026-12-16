import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized environment configuration loaded from `.env` with `--dart-define` / safe defaults.
abstract final class EnvConfig {
  static String _read(String key, {String fallback = ''}) {
    if (dotenv.isInitialized) {
      final value = dotenv.maybeGet(key)?.trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return fallback;
  }

  static String get apiBaseUrl {
    const defined = String.fromEnvironment('API_BASE_URL');
    if (defined.isNotEmpty) return defined;
    return _read(
      'API_BASE_URL',
      fallback: 'https://fit-nstyle.koyeb.app/api/v1',
    );
  }

  static int get apiTimeoutSeconds {
    final raw = _read('API_TIMEOUT_SECONDS', fallback: '15');
    return int.tryParse(raw) ?? 15;
  }

  static String get supabaseUrl => _read(
    'SUPABASE_URL',
    fallback: 'https://akktidjxmolsjghhuljy.supabase.co',
  );

  static String get supabasePublishableKey => _read(
    'SUPABASE_PUBLISHABLE_KEY',
    fallback: 'sb_publishable_1IJLB_21p2nxjXGK7oFwmg_BOsoFgM_',
  );

  static String get supabaseRedirectUrl => _read(
    'SUPABASE_REDIRECT_URL',
    fallback: 'io.supabase.aureliastudio://login-callback/',
  );

  static String get googleWebClientId {
    const defined = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
    if (defined.isNotEmpty) return defined;
    return _read('GOOGLE_WEB_CLIENT_ID');
  }

  static String get googleIosClientId {
    const defined = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
    if (defined.isNotEmpty) return defined;
    return _read('GOOGLE_IOS_CLIENT_ID');
  }
}
