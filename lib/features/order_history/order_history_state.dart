import 'models/order.dart';

class OrderHistoryState {
  final bool isLoading;
  final String? errorMessage;
  final List<Order> orders;
  final String filterStatus; // 'All', 'Delivered', 'Pending', 'Processing', 'Cancelled'

  const OrderHistoryState({
    this.isLoading = false,
    this.errorMessage,
    this.orders = const [],
    this.filterStatus = 'All',
  });

  OrderHistoryState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Order>? orders,
    String? filterStatus,
  }) {
    return OrderHistoryState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      orders: orders ?? this.orders,
      filterStatus: filterStatus ?? this.filterStatus,
    );
  }

  List<Order> get filteredOrders {
    if (filterStatus == 'All') return orders;
    return orders.where((o) => o.orderStatus == filterStatus).toList();
  }
}
