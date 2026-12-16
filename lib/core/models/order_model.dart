/// Represents a customer order summary and fulfillment status.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.dateLabel,
    required this.status,
    required this.total,
    required this.itemCount,
    required this.shippingAddress,
    this.paymentMethod = 'Cash on Delivery',
  });

  final String id;
  final String dateLabel;
  final String status;
  final double total;
  final int itemCount;
  final String shippingAddress;
  final String paymentMethod;

  OrderModel copyWith({
    String? id,
    String? dateLabel,
    String? status,
    double? total,
    int? itemCount,
    String? shippingAddress,
    String? paymentMethod,
  }) {
    return OrderModel(
      id: id ?? this.id,
      dateLabel: dateLabel ?? this.dateLabel,
      status: status ?? this.status,
      total: total ?? this.total,
      itemCount: itemCount ?? this.itemCount,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ?? '',
      dateLabel: json['dateLabel'] as String? ?? '',
      status: json['status'] as String? ?? 'Processing',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      shippingAddress: json['shippingAddress'] as String? ?? '',
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash on Delivery',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'dateLabel': dateLabel,
    'status': status,
    'total': total,
    'itemCount': itemCount,
    'shippingAddress': shippingAddress,
    'paymentMethod': paymentMethod,
  };
}
