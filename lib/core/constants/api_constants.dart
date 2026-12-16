import 'package:e_commerce_app/core/constants/env_config.dart';

/// Backend REST API endpoints and configuration aligned with FitNSTYLE API docs.
abstract final class ApiConstants {
  static String get baseUrl => EnvConfig.apiBaseUrl;

  static Duration get requestTimeout =>
      Duration(seconds: EnvConfig.apiTimeoutSeconds);

  // Public Health & Product Catalog Endpoints (Auth endpoints skipped per Supabase Auth)
  static const String health = '/health';
  static const String products = '/products';
  static String productById(int id) => '/products/$id';
  static const String categories = '/categories';
}
