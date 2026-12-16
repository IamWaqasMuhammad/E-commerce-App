import 'package:e_commerce_app/core/models/product_model.dart';

/// Represents the response payload from `GET /health`.
class HealthStatusModel {
  const HealthStatusModel({
    required this.success,
    required this.status,
    required this.service,
    required this.version,
    required this.environment,
    required this.timestamp,
  });

  final bool success;
  final String status;
  final String service;
  final String version;
  final String environment;
  final String timestamp;

  factory HealthStatusModel.fromJson(Map<String, dynamic> json) {
    return HealthStatusModel(
      success: json['success'] as bool? ?? false,
      status: json['status'] as String? ?? 'unknown',
      service: json['service'] as String? ?? '',
      version: json['version'] as String? ?? '',
      environment: json['environment'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
    );
  }
}

/// Represents the response envelope from `GET /products`.
class ProductsResponseModel {
  const ProductsResponseModel({
    required this.success,
    required this.count,
    required this.appliedFilters,
    required this.data,
  });

  final bool success;
  final int count;
  final Map<String, String> appliedFilters;
  final List<ProductModel> data;

  factory ProductsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawFilters =
        (json['appliedFilters'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final rawData = (json['data'] as List<dynamic>?) ?? <dynamic>[];

    return ProductsResponseModel(
      success: json['success'] as bool? ?? true,
      count: (json['count'] as num?)?.toInt() ?? rawData.length,
      appliedFilters: rawFilters.map(
        (key, value) => MapEntry<String, String>(key, value.toString()),
      ),
      data: rawData
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList(),
    );
  }
}

/// Price range bounds returned inside `GET /categories`.
class PriceRangeModel {
  const PriceRangeModel({required this.min, required this.max});

  final double min;
  final double max;

  factory PriceRangeModel.fromJson(Map<String, dynamic> json) {
    return PriceRangeModel(
      min: (json['min'] as num?)?.toDouble() ?? 0.0,
      max: (json['max'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Distinct category attribute map returned from `GET /categories`.
class CategoriesResponseModel {
  const CategoriesResponseModel({
    required this.genderCategories,
    required this.productTypes,
    required this.sizes,
    required this.priceRange,
    required this.totalProducts,
  });

  final List<String> genderCategories;
  final List<String> productTypes;
  final List<String> sizes;
  final PriceRangeModel priceRange;
  final int totalProducts;

  factory CategoriesResponseModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    return CategoriesResponseModel(
      genderCategories:
          (data['genderCategories'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>[],
      productTypes:
          (data['productTypes'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>[],
      sizes:
          (data['sizes'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>[],
      priceRange: PriceRangeModel.fromJson(
        (data['priceRange'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      totalProducts: (data['totalProducts'] as num?)?.toInt() ?? 0,
    );
  }
}
