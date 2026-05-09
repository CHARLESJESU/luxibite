class OrderResponse {
  final List<Order>? responseData;
  final String? statusDescription;
  final String? statusCode;

  OrderResponse({
    this.responseData,
    this.statusDescription,
    this.statusCode,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      responseData: json['responseData'] != null
          ? (json['responseData'] as List).map((i) => Order.fromJson(i)).toList()
          : null,
      statusDescription: json['statusDescription'],
      statusCode: json['statusCode'],
    );
  }
}

class Order {
  final int? orderId;
  final String? orderCode;
  final String? userCode;
  final String? userName;
  final String? restaurantCode;
  final String? orderStatus;
  final double? totalAmount;
  final String? createdDate;
  final String? createdTime;
  final String? deliveredDate;
  final String? deliveredTime;
  final Address? address;
  final List<OrderItem>? items;

  Order({
    this.orderId,
    this.orderCode,
    this.userCode,
    this.userName,
    this.restaurantCode,
    this.orderStatus,
    this.totalAmount,
    this.createdDate,
    this.createdTime,
    this.deliveredDate,
    this.deliveredTime,
    this.address,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['orderId'],
      orderCode: json['orderCode'],
      userCode: json['userCode'],
      userName: json['userName'],
      restaurantCode: json['restaurantCode'],
      orderStatus: json['orderStatus'],
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      createdDate: json['createdDate'],
      createdTime: json['createdTime'],
      deliveredDate: json['deliveredDate'],
      deliveredTime: json['deliveredTime'],
      address: json['address'] != null ? Address.fromJson(json['address']) : null,
      items: json['items'] != null
          ? (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList()
          : null,
    );
  }
}

class Address {
  final String? buildingNameandstreet;
  final String? area;
  final String? city;
  final String? state;
  final String? country;
  final String? pincode;

  Address({
    this.buildingNameandstreet,
    this.area,
    this.city,
    this.state,
    this.country,
    this.pincode,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      buildingNameandstreet: json['buildingNameandstreet'],
      area: json['area'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      pincode: json['pincode'],
    );
  }

  String get fullAddress => 
    '${buildingNameandstreet ?? ''}, ${area ?? ''}, ${city ?? ''}, ${state ?? ''} - ${pincode ?? ''}';
}

class OrderItem {
  final int? orderItemId;
  final String? foodCode;
  final String? foodName;
  final int? quantity;
  final double? price;
  final String? orderCode;

  OrderItem({
    this.orderItemId,
    this.foodCode,
    this.foodName,
    this.quantity,
    this.price,
    this.orderCode,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      orderItemId: json['orderItemId'],
      foodCode: json['foodCode'],
      foodName: json['foodName'],
      quantity: json['quantity'],
      price: (json['price'] as num?)?.toDouble(),
      orderCode: json['orderCode'],
    );
  }
}
