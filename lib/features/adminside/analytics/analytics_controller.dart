import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import '../dashboard/dashboard_model.dart';
import 'analytics_state.dart';

final analyticsControllerProvider = NotifierProvider<AnalyticsController, AnalyticsState>(
  AnalyticsController.new,
);

class AnalyticsController extends Notifier<AnalyticsState> {
  @override
  AnalyticsState build() {
    return const AnalyticsState();
  }

  Future<void> fetchAnalyticsData() async {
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
      final response = await apiService.getRestaurantOrderAnalytics(
        restaurantCode: restaurantCode.toString(),
      );

      if (response.data != null && response.data['statusCode'] == '200') {
        final analytics = DashboardAnalytics.fromJson(response.data['responseData']);
        state = state.copyWith(
          isLoading: false,
          analytics: analytics,
        );
      } else {
        final errorMessage = response.data['statusDescription'] ?? 'Failed to fetch analytics data';
        state = state.copyWith(
          isLoading: false,
          errorMessage: errorMessage,
        );
      }
    } catch (e) {
      appLogger.e('Error fetching analytics data: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred while fetching analytics data',
      );
    }
  }
}
