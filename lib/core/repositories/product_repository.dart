import 'package:e_commerce_app/core/constants/api_constants.dart';
import 'package:e_commerce_app/core/models/categories_response_model.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/services/api_service.dart';

/// Contract for all non-auth product, category, and health endpoints.
abstract class ProductRepository {
  Future<HealthStatusModel> checkHealth();

  Future<ProductsResponseModel> getProducts({
    String? gender,
    String? type,
    String? search,
  });

  Future<ProductModel> getProductById(int id);

  Future<CategoriesResponseModel> getCategories();
}

/// REST API implementation targeting FitNSTYLE `/health`, `/products`, `/products/:id`, `/categories`.
class ApiProductRepository implements ProductRepository {
  ApiProductRepository(this._apiService);

  final ApiService _apiService;

  @override
  Future<HealthStatusModel> checkHealth() async {
    final json = await _apiService.getJson(ApiConstants.health);
    return HealthStatusModel.fromJson(json);
  }

  @override
  Future<ProductsResponseModel> getProducts({
    String? gender,
    String? type,
    String? search,
  }) async {
    final query = <String, String>{};
    if (gender != null && gender.trim().isNotEmpty) {
      query['gender'] = gender.trim().toLowerCase();
    }
    if (type != null && type.trim().isNotEmpty) {
      query['type'] = type.trim().toLowerCase();
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final json = await _apiService.getJson(
      ApiConstants.products,
      queryParameters: query.isEmpty ? null : query,
    );
    return ProductsResponseModel.fromJson(json);
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final json = await _apiService.getJson(ApiConstants.productById(id));
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    return ProductModel.fromJson(data);
  }

  @override
  Future<CategoriesResponseModel> getCategories() async {
    final json = await _apiService.getJson(ApiConstants.categories);
    return CategoriesResponseModel.fromJson(json);
  }
}
