import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'order_history_state.dart';
import 'models/order.dart';

final orderHistoryControllerProvider =
    NotifierProvider<OrderHistoryController, OrderHistoryState>(
        OrderHistoryController.new);

class OrderHistoryController extends Notifier<OrderHistoryState> {
  @override
  OrderHistoryState build() => const OrderHistoryState();

  Future<void> loadOrders({bool forceRefresh = false}) async {
    if (!forceRefresh && state.orders.isNotEmpty && !state.isLoading) {
      appLogger.d('Using cached order history from state');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final storage = ref.read(storageServiceProvider);
      final userData = await storage.get();
      final userCode =
          (userData?['usercode'] ?? userData?['userCode'])?.toString();

      if (userCode == null || userCode.isEmpty) {
        state = state.copyWith(
            isLoading: false, errorMessage: 'No user code in storage');
        return;
      }

      final api = ref.read(apiServiceProvider);
      final response = await api.getOrders(userCode: userCode);

      List<dynamic> data = [];
      if (response.data is Map) {
        data = response.data['responseData'] ?? response.data['data'] ?? [];
      } else if (response.data is List) {
        data = response.data as List<dynamic>;
      }

      final orders = data
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();

      // Sort by created date descending (newest first)
      orders.sort((a, b) => b.createdDate.compareTo(a.createdDate));

      state = state.copyWith(isLoading: false, orders: orders);

      appLogger.d('✅ Loaded ${orders.length} orders from API');
    } catch (e) {
      String msg = e.toString();
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) msg = data['message'];
      }
      appLogger.e('Order history load error', error: e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  void setFilterStatus(String status) {
    state = state.copyWith(filterStatus: status);
  }
}
