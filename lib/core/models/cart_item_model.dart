import 'package:e_commerce_app/core/models/product_model.dart';

/// Represents an item inside the user's shopping bag with variant selections.
class CartItemModel {
  const CartItemModel({
    required this.product,
    required this.selectedSize,
    required this.selectedColor,
    this.quantity = 1,
  });

  final ProductModel product;
  final String selectedSize;
  final String selectedColor;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartItemModel copyWith({
    ProductModel? product,
    String? selectedSize,
    String? selectedColor,
    int? quantity,
  }) {
    return CartItemModel(
      product: product ?? this.product,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(
        (json['product'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      selectedSize: json['selectedSize'] as String? ?? 'M',
      selectedColor: json['selectedColor'] as String? ?? 'Default',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'product': product.toJson(),
    'selectedSize': selectedSize,
    'selectedColor': selectedColor,
    'quantity': quantity,
  };
}
