import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/repositories/product_repository.dart';

/// Encapsulates `GET /products/:id` resolution, gallery images, and related pieces.
class ProductDetailsRepository {
  ProductDetailsRepository(this._productRepository);

  final ProductRepository _productRepository;

  Future<ProductModel> fetchProduct(Object? arguments) async {
    if (arguments is ProductModel) {
      try {
        return await _productRepository.getProductById(arguments.id);
      } catch (_) {
        return arguments;
      }
    }

    if (arguments is int) {
      return _productRepository.getProductById(arguments);
    }

    final response = await _productRepository.getProducts();
    if (response.data.isNotEmpty) {
      return response.data.first;
    }
    throw StateError('No products returned from API.');
  }

  Future<List<ProductModel>> fetchRelatedProducts(ProductModel current) async {
    try {
      final response = await _productRepository.getProducts(
        gender: current.genderCategory,
      );
      return response.data
          .where((item) => item.id != current.id)
          .take(4)
          .toList();
    } catch (_) {
      return const <ProductModel>[];
    }
  }

  List<String> buildGalleryImages(ProductModel product) {
    if (product.imageUrl.trim().isEmpty) return const <String>[];
    return <String>[product.imageUrl];
  }

  List<String> buildColorOptions(ProductModel product) {
    final baseColor = product.subtitle.contains('·')
        ? product.subtitle.split('·').first.trim()
        : 'Atelier Signature';
    final options = <String>[baseColor];
    for (final tone in const <String>[
      'Atelier Noir',
      'Warm Camel',
      'Espresso',
    ]) {
      if (options.length >= 3) break;
      if (!options.any((c) => c.toLowerCase() == tone.toLowerCase())) {
        options.add(tone);
      }
    }
    return options;
  }
}
