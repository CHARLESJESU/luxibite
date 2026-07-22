import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'dashboard_model.dart';
import 'dashboard_state.dart';

final dashboardControllerProvider = NotifierProvider<DashboardController, DashboardState>(
  DashboardController.new,
);

class DashboardController extends Notifier<DashboardState> {
  @override
  DashboardState build() {
    // We don't call fetchDashboardData here to avoid side effects during build
    // The UI should call it in a post-frame callback or when needed
    return const DashboardState();
  }

  Future<void> fetchDashboardData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final storageService = ref.read(storageServiceProvider);
      final userData = await storageService.get();
      
      // Get linkedrestaurantcode from local storage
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
          isRestaurantNotFound: false,
        );
        fetchSalesInsights(restaurantCode.toString());
      } else {
        final statusDescription = response.data?['statusDescription']?.toString() ?? '';
        final isNotFound = statusDescription.toLowerCase().contains('restaurant not found') || 
                          response.data?['statusCode'] == '404';
        
        state = state.copyWith(
          isLoading: false,
          errorMessage: statusDescription.isNotEmpty ? statusDescription : 'Failed to fetch dashboard data',
          isRestaurantNotFound: isNotFound,
        );
      }
    } catch (e) {
      appLogger.e('Error fetching dashboard data: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred while fetching dashboard data',
      );
    }
  }

  Future<void> fetchSalesInsights(String restaurantCode) async {
    state = state.copyWith(isInsightsLoading: true);
    try {
      final apiService = ref.read(apiServiceProvider);
      final response = await apiService.getSalesInsights(restaurantCode: restaurantCode);
      final raw = response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : null;
      final data = raw?['responseData'] ?? raw;
      if (data is Map<String, dynamic>) {
        state = state.copyWith(
          isInsightsLoading: false,
          salesInsights: SalesInsightsData.fromJson(data),
        );
      } else {
        state = state.copyWith(isInsightsLoading: false);
      }
    } catch (e) {
      appLogger.e('Error fetching sales insights: $e');
      state = state.copyWith(isInsightsLoading: false);
    }
  }
}
