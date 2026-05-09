import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/featureapiconnection/api_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/styles/logger.dart';
import '../models/order.dart';
import 'order_detail_state.dart';

final orderDetailControllerProvider =
    NotifierProvider.family<OrderDetailController, OrderDetailState, Order>(
        OrderDetailController.new);

class OrderDetailController extends Notifier<OrderDetailState> {
  OrderDetailController(this.initialOrder);

  final Order initialOrder;

  @override
  OrderDetailState build() => OrderDetailState(order: initialOrder);

  Future<void> loadFoodDetails() async {
    if (state.order == null) return;

    state = state.copyWith(isFetchingFoodDetails: true, errorMessage: null);
    try {
      final storage = ref.read(storageServiceProvider);
      final userData = await storage.get();
      final linkedRestaurantCode = (userData?['linkedrestaurantcode'] ??
              userData?['restaurantCode'] ??
              userData?['linkedRestaurantCode'])
          ?.toString();

      if (linkedRestaurantCode == null || linkedRestaurantCode.isEmpty) {
        state = state.copyWith(
          isFetchingFoodDetails: false,
          errorMessage: 'No restaurant code in storage',
        );
        return;
      }

      final api = ref.read(apiServiceProvider);
      final foodDetailsList = <FoodDetailItem>[];

      for (var item in state.order!.items) {
        try {
          final response = await api.getFoodDetails(
            restaurantCode: linkedRestaurantCode,
            foodCode: item.foodCode,
          );

          String foodName = item.foodCode;
          if (response.data is Map) {
            final data = response.data['responseData'] ?? response.data;
            if (data is Map && data['foodname'] != null) {
              foodName = data['foodname'].toString();
            }
          }

          foodDetailsList.add(FoodDetailItem(
            foodName: foodName,
            quantity: item.quantity,
            price: item.price,
            foodCode: item.foodCode,
          ));
        } catch (e) {
          appLogger.e('Failed to fetch food details for ${item.foodCode}',
              error: e);
          foodDetailsList.add(FoodDetailItem(
            foodName: item.foodCode,
            quantity: item.quantity,
            price: item.price,
            foodCode: item.foodCode,
          ));
        }
      }

      state = state.copyWith(
        isFetchingFoodDetails: false,
        foodDetails: foodDetailsList,
      );
    } catch (e) {
      appLogger.e('Failed to load food details', error: e);
      state = state.copyWith(
        isFetchingFoodDetails: false,
        errorMessage: e.toString(),
      );
    }
  }

  void reorderItems() {
    appLogger.d('Reorder items for order: ${state.order?.orderCode}');
  }
}
