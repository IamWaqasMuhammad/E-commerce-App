import 'package:e_commerce_app/core/constants/env_config.dart';

/// Supabase & Google OAuth configuration loaded from `.env` / `--dart-define`.
abstract final class AuthConfig {
  static String get redirectUrl => EnvConfig.supabaseRedirectUrl;

  static String get googleWebClientId => EnvConfig.googleWebClientId;

  static String get googleIosClientId => EnvConfig.googleIosClientId;
}
