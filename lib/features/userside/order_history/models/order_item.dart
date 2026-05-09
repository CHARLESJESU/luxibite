class OrderItem {
  final int orderItemId;
  final String foodCode;
  final int quantity;
  final double price;
  final String orderCode;

  OrderItem({
    required this.orderItemId,
    required this.foodCode,
    required this.quantity,
    required this.price,
    required this.orderCode,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        orderItemId: (json['orderItemId'] as num?)?.toInt() ?? 0,
        foodCode: json['foodCode'] ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        orderCode: json['orderCode'] ?? '',
      );
}
