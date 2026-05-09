import 'address.dart';
import 'order_item.dart';

class Order {
  final int orderId;
  final String orderCode;
  final String userCode;
  final String restaurantCode;
  final String orderStatus;
  final double totalAmount;
  final String createdDate;
  final String createdTime;
  final String? deliveredDate;
  final String? deliveredTime;
  final Address address;
  final List<OrderItem> items;

  Order({
    required this.orderId,
    required this.orderCode,
    required this.userCode,
    required this.restaurantCode,
    required this.orderStatus,
    required this.totalAmount,
    required this.createdDate,
    required this.createdTime,
    this.deliveredDate,
    this.deliveredTime,
    required this.address,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        orderId: (json['orderId'] as num?)?.toInt() ?? 0,
        orderCode: json['orderCode'] ?? '',
        userCode: json['userCode'] ?? '',
        restaurantCode: json['restaurantCode'] ?? '',
        orderStatus: json['orderStatus'] ?? '',
        totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
        createdDate: json['createdDate'] ?? '',
        createdTime: json['createdTime'] ?? '',
        deliveredDate: json['deliveredDate'],
        deliveredTime: json['deliveredTime'],
        address: Address.fromJson(json['address'] ?? {}),
        items: (json['items'] as List?)
                ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
