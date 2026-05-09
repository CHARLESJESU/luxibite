import '../models/order.dart';

class FoodDetailItem {
  final String foodName;
  final int quantity;
  final double price;
  final String foodCode;

  FoodDetailItem({
    required this.foodName,
    required this.quantity,
    required this.price,
    required this.foodCode,
  });
}

class OrderDetailState {
  final bool isLoading;
  final String? errorMessage;
  final Order? order;
  final List<FoodDetailItem> foodDetails;
  final bool isFetchingFoodDetails;

  const OrderDetailState({
    this.isLoading = false,
    this.errorMessage,
    this.order,
    this.foodDetails = const [],
    this.isFetchingFoodDetails = false,
  });

  OrderDetailState copyWith({
    bool? isLoading,
    String? errorMessage,
    Order? order,
    List<FoodDetailItem>? foodDetails,
    bool? isFetchingFoodDetails,
  }) {
    return OrderDetailState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      order: order ?? this.order,
      foodDetails: foodDetails ?? this.foodDetails,
      isFetchingFoodDetails: isFetchingFoodDetails ?? this.isFetchingFoodDetails,
    );
  }
}
