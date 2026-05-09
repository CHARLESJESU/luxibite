class FoodItem {
  final int foodId;
  final String foodCode;
  final String foodName;
  final double cost;
  final String foodImage;
  final String modeOfFood;
  final String foodCategory;
  final String restaurantCode;
  final bool isAvailable;
  final String foodDescription;

  FoodItem({
    required this.foodId,
    required this.foodCode,
    required this.foodName,
    required this.cost,
    required this.foodImage,
    required this.modeOfFood,
    required this.foodCategory,
    required this.restaurantCode,
    required this.isAvailable,
    required this.foodDescription,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        foodId: (json['foodid'] as num?)?.toInt() ?? 0,
        foodCode: json['foodcode'] ?? '',
        foodName: json['foodname'] ?? '',
        cost: (json['cost'] as num?)?.toDouble() ?? 0.0,
        foodImage: json['foodimage'] ?? '',
        modeOfFood: json['modeoffood'] ?? '',
        foodCategory: json['foodcategory'] ?? '',
        restaurantCode: json['restaurantCode'] ?? '',
        isAvailable: json['isAvailable'] == null
            ? true
            : (json['isAvailable'] is bool
                ? json['isAvailable'] as bool
                : (json['isAvailable'].toString().toLowerCase() == 'true')),
        foodDescription: json['fooddescription'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'foodid': foodId,
        'foodcode': foodCode,
        'foodname': foodName,
        'cost': cost,
        'foodimage': foodImage,
        'modeoffood': modeOfFood,
        'foodcategory': foodCategory,
        'restaurantCode': restaurantCode,
        'isAvailable': isAvailable,
        'fooddescription': foodDescription,
      };
}
