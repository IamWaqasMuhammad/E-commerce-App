import 'package:e_commerce_app/core/repositories/product_repository.dart';
import 'package:e_commerce_app/core/services/api_service.dart';
import 'package:e_commerce_app/features/categories/controller/categories_controller.dart';
import 'package:get/get.dart';

/// Lazily registers [ApiService], [ProductRepository], and [CategoriesController].
class CategoriesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ApiService>()) {
      Get.lazyPut<ApiService>(() => ApiService(), fenix: true);
    }
    if (!Get.isRegistered<ProductRepository>()) {
      Get.lazyPut<ProductRepository>(
        () => ApiProductRepository(Get.find<ApiService>()),
        fenix: true,
      );
    }
    Get.lazyPut<CategoriesController>(
      () => CategoriesController(Get.find<ProductRepository>()),
    );
  }
}
