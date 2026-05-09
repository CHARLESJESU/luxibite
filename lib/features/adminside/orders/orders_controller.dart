import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'orders_model.dart';
import 'orders_state.dart';

final ordersControllerProvider = NotifierProvider<OrdersController, OrdersState>(
  OrdersController.new,
);

class OrdersController extends Notifier<OrdersState> {
  @override
  OrdersState build() {
    return const OrdersState();
  }

  Future<void> fetchOrders() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final storageService = ref.read(storageServiceProvider);
      final userData = await storageService.get();
      
      final restaurantCode = userData?['linkedrestaurantcode'];
      
      if (restaurantCode == null || restaurantCode.toString().isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Restaurant code not found. Please register or select a restaurant.',
        );
        return;
      }

      final apiService = ref.read(apiServiceProvider);
      final response = await apiService.getRestaurantOrders(
        restaurantCode: restaurantCode.toString(),
      );

      if (response.data != null && response.data['statusCode'] == '200') {
        final orderResponse = OrderResponse.fromJson(response.data);
        state = state.copyWith(
          isLoading: false,
          orders: orderResponse.responseData,
        );
      } else {
        final errorMessage = response.data['statusDescription'] ?? 'Failed to fetch orders';
        state = state.copyWith(
          isLoading: false,
          errorMessage: errorMessage,
        );
      }
    } catch (e) {
      appLogger.e('Error fetching orders: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred while fetching orders',
      );
    }
  }
}
