import 'orders_model.dart';

class OrdersState {
  final bool isLoading;
  final List<Order>? orders;
  final String? errorMessage;

  const OrdersState({
    this.isLoading = false,
    this.orders,
    this.errorMessage,
  });

  OrdersState copyWith({
    bool? isLoading,
    List<Order>? orders,
    String? errorMessage,
  }) {
    return OrdersState(
      isLoading: isLoading ?? this.isLoading,
      orders: orders ?? this.orders,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
