/// Represents a fashion catalog item aligned with the backend API schema.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.rating,
    required this.genderCategory,
    required this.productType,
    required this.sizes,
    required this.inStock,
    required this.imageUrl,
    this.subtitle = '',
    this.badge,
    this.collectionTag = 'ALL',
    this.isTrending = false,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final double rating;
  final String genderCategory;
  final String productType;
  final List<String> sizes;
  final bool inStock;
  final String imageUrl;
  final String subtitle;
  final String? badge;
  final String collectionTag;
  final bool isTrending;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final gender = json['genderCategory'] as String? ?? '';
    final type = json['productType'] as String? ?? '';
    final rawSubtitle = (json['subtitle'] as String? ?? '').trim();
    final rawCollectionTag = (json['collectionTag'] as String? ?? '').trim();

    String buildSubtitle() {
      if (rawSubtitle.isNotEmpty) return rawSubtitle;
      final parts = <String>[
        if (gender.isNotEmpty) _capitalize(gender),
        if (type.isNotEmpty) _capitalize(type),
      ];
      return parts.join(' · ');
    }

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      genderCategory: gender,
      productType: type,
      sizes:
          (json['sizes'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>[],
      inStock: json['inStock'] as bool? ?? true,
      imageUrl: json['imageUrl'] as String? ?? '',
      subtitle: buildSubtitle(),
      badge: json['badge'] as String?,
      collectionTag: rawCollectionTag.isNotEmpty
          ? rawCollectionTag
          : (type.isNotEmpty ? type.toUpperCase() : 'ALL'),
      isTrending: json['isTrending'] as bool? ?? false,
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'rating': rating,
    'genderCategory': genderCategory,
    'productType': productType,
    'sizes': sizes,
    'inStock': inStock,
    'imageUrl': imageUrl,
  };
}
