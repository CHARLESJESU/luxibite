class OrderAnalysisResponse {
  final String usercode;
  final String username;
  final OrderSummary orderSummary;
  final List<HighlyOrderedFood> highlyOrderedFoods;
  final List<ProcessingOrder> processingOrders;
  final List<RecentOrder> recentOrders;
  final AiSuggestion aiSuggestion;
  final ConnectedRestaurant connectedRestaurant;
  final UserDetails userDetails;

  OrderAnalysisResponse({
    required this.usercode,
    required this.username,
    required this.orderSummary,
    required this.highlyOrderedFoods,
    required this.processingOrders,
    required this.recentOrders,
    required this.aiSuggestion,
    required this.connectedRestaurant,
    required this.userDetails,
  });

  factory OrderAnalysisResponse.fromJson(Map<String, dynamic> json) {
    return OrderAnalysisResponse(
      usercode: json['usercode'] ?? '',
      username: json['username'] ?? '',
      orderSummary: OrderSummary.fromJson(json['order_summary'] ?? {}),
      highlyOrderedFoods: (json['highly_ordered_foods'] as List?)
              ?.map((e) => HighlyOrderedFood.fromJson(e))
              .toList() ??
          [],
      processingOrders: (json['processing_orders'] as List?)
              ?.map((e) => ProcessingOrder.fromJson(e))
              .toList() ??
          [],
      recentOrders: (json['recent_orders'] as List?)
              ?.map((e) => RecentOrder.fromJson(e))
              .toList() ??
          [],
      aiSuggestion: AiSuggestion.fromJson(json['ai_suggestion'] ?? {}),
      connectedRestaurant:
          ConnectedRestaurant.fromJson(json['connected_restaurent'] ?? {}),
      userDetails: UserDetails.fromJson(json['user_details'] ?? {}),
    );
  }
}

class OrderSummary {
  final int totalOrders;
  final int totalSpent;
  final int deliveredCount;
  final int processingCount;
  final int cancelledCount;

  OrderSummary({
    required this.totalOrders,
    required this.totalSpent,
    required this.deliveredCount,
    required this.processingCount,
    required this.cancelledCount,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      totalOrders: json['total_orders'] ?? 0,
      totalSpent: json['total_spent'] ?? 0,
      deliveredCount: json['delivered_count'] ?? 0,
      processingCount: json['processing_count'] ?? 0,
      cancelledCount: json['cancelled_count'] ?? 0,
    );
  }
}

class HighlyOrderedFood {
  final String foodcode;
  final String foodname;
  final String foodcategory;
  final String modeoffood;
  final int cost;
  final bool isAvailable;
  final int totalOrdered;

  HighlyOrderedFood({
    required this.foodcode,
    required this.foodname,
    required this.foodcategory,
    required this.modeoffood,
    required this.cost,
    required this.isAvailable,
    required this.totalOrdered,
  });

  factory HighlyOrderedFood.fromJson(Map<String, dynamic> json) {
    return HighlyOrderedFood(
      foodcode: json['foodcode'] ?? '',
      foodname: json['foodname'] ?? '',
      foodcategory: json['foodcategory'] ?? '',
      modeoffood: json['modeoffood'] ?? '',
      cost: json['cost'] ?? 0,
      isAvailable: json['is_available'] ?? false,
      totalOrdered: json['total_ordered'] ?? 0,
    );
  }
}

class ProcessingOrder {
  final String ordercode;
  final int totalAmount;
  final String createdDate;
  final String createdTime;
  final String items;

  ProcessingOrder({
    required this.ordercode,
    required this.totalAmount,
    required this.createdDate,
    required this.createdTime,
    required this.items,
  });

  factory ProcessingOrder.fromJson(Map<String, dynamic> json) {
    return ProcessingOrder(
      ordercode: json['ordercode'] ?? '',
      totalAmount: json['total_amount'] ?? 0,
      createdDate: json['created_date'] ?? '',
      createdTime: json['created_time'] ?? '',
      items: json['items'] ?? '',
    );
  }
}

class RecentOrder {
  final String ordercode;
  final String orderStatus;
  final int totalAmount;
  final String createdDate;
  final String items;

  RecentOrder({
    required this.ordercode,
    required this.orderStatus,
    required this.totalAmount,
    required this.createdDate,
    required this.items,
  });

  factory RecentOrder.fromJson(Map<String, dynamic> json) {
    return RecentOrder(
      ordercode: json['ordercode'] ?? '',
      orderStatus: json['order_status'] ?? '',
      totalAmount: json['total_amount'] ?? 0,
      createdDate: json['created_date'] ?? '',
      items: json['items'] ?? '',
    );
  }
}

class AiSuggestion {
  final String label;
  final List<RecommendedFood> recommended;

  AiSuggestion({
    required this.label,
    required this.recommended,
  });

  factory AiSuggestion.fromJson(Map<String, dynamic> json) {
    return AiSuggestion(
      label: json['label'] ?? '',
      recommended: (json['recommended'] as List?)
              ?.map((e) => RecommendedFood.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class RecommendedFood {
  final int foodid;
  final String foodcode;
  final String foodname;
  final int cost;
  final String foodimage;
  final String modeoffood;
  final String foodcategory;
  final String restaurantCode;
  final bool isAvailable;
  final String fooddescription;

  RecommendedFood({
    required this.foodid,
    required this.foodcode,
    required this.foodname,
    required this.cost,
    required this.foodimage,
    required this.modeoffood,
    required this.foodcategory,
    required this.restaurantCode,
    required this.isAvailable,
    required this.fooddescription,
  });

  factory RecommendedFood.fromJson(Map<String, dynamic> json) {
    return RecommendedFood(
      foodid: json['foodid'] ?? 0,
      foodcode: json['foodcode'] ?? '',
      foodname: json['foodname'] ?? '',
      cost: json['cost'] ?? 0,
      foodimage: json['foodimage'] ?? '',
      modeoffood: json['modeoffood'] ?? '',
      foodcategory: json['foodcategory'] ?? '',
      restaurantCode: json['restaurantCode'] ?? '',
      isAvailable: json['isAvailable'] ?? false,
      fooddescription: json['fooddescription'] ?? '',
    );
  }
}

class ConnectedRestaurant {
  final int restaurantId;
  final String restaurantCode;
  final String userCode;
  final String restaurantName;
  final String restaurantType;
  final String restaurantcontactNumber;
  final String ownerName;
  final String ownerMobileNumber;
  final String ownerEmail;
  final Map<String, dynamic> address;
  final String gstNumber;
  final String fssaiLicenseNumber;
  final String openingTime;
  final String closingTime;
  final bool isPureVeg;
  final bool supportsDineIn;
  final bool supportsDelivery;

  ConnectedRestaurant({
    required this.restaurantId,
    required this.restaurantCode,
    required this.userCode,
    required this.restaurantName,
    required this.restaurantType,
    required this.restaurantcontactNumber,
    required this.ownerName,
    required this.ownerMobileNumber,
    required this.ownerEmail,
    required this.address,
    required this.gstNumber,
    required this.fssaiLicenseNumber,
    required this.openingTime,
    required this.closingTime,
    required this.isPureVeg,
    required this.supportsDineIn,
    required this.supportsDelivery,
  });

  factory ConnectedRestaurant.fromJson(Map<String, dynamic> json) {
    return ConnectedRestaurant(
      restaurantId: json['restaurantId'] ?? 0,
      restaurantCode: json['restaurantCode'] ?? '',
      userCode: json['userCode'] ?? '',
      restaurantName: json['restaurantName'] ?? '',
      restaurantType: json['restaurantType'] ?? '',
      restaurantcontactNumber: json['restaurantcontactNumber'] ?? '',
      ownerName: json['ownerName'] ?? '',
      ownerMobileNumber: json['ownerMobileNumber'] ?? '',
      ownerEmail: json['ownerEmail'] ?? '',
      address: json['address'] ?? {},
      gstNumber: json['gstNumber'] ?? '',
      fssaiLicenseNumber: json['fssaiLicenseNumber'] ?? '',
      openingTime: json['openingTime'] ?? '',
      closingTime: json['closingTime'] ?? '',
      isPureVeg: json['isPureVeg'] ?? false,
      supportsDineIn: json['supportsDineIn'] ?? false,
      supportsDelivery: json['supportsDelivery'] ?? false,
    );
  }
}

class UserDetails {
  final int userid;
  final String usercode;
  final String linkedrestaurantcode;
  final String username;
  final String useremail;
  final String phoneNumber;
  final String userpassword;
  final Map<String, dynamic> address;
  final bool isaddressprvided;
  final bool isrestaurentowner;

  UserDetails({
    required this.userid,
    required this.usercode,
    required this.linkedrestaurantcode,
    required this.username,
    required this.useremail,
    required this.phoneNumber,
    required this.userpassword,
    required this.address,
    required this.isaddressprvided,
    required this.isrestaurentowner,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      userid: json['userid'] ?? 0,
      usercode: json['usercode'] ?? '',
      linkedrestaurantcode: json['linkedrestaurantcode'] ?? '',
      username: json['username'] ?? '',
      useremail: json['useremail'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      userpassword: json['userpassword'] ?? '',
      address: json['address'] ?? {},
      isaddressprvided: json['isaddressprvided'] ?? false,
      isrestaurentowner: json['isrestaurentowner'] ?? false,
    );
  }
}
