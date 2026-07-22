import 'dashboard_model.dart';

class DashboardState {
  final bool isLoading;
  final DashboardAnalytics? analytics;
  final String? errorMessage;
  final bool isRestaurantNotFound;
  final bool isInsightsLoading;
  final SalesInsightsData? salesInsights;

  const DashboardState({
    this.isLoading = false,
    this.analytics,
    this.errorMessage,
    this.isRestaurantNotFound = false,
    this.isInsightsLoading = false,
    this.salesInsights,
  });

  DashboardState copyWith({
    bool? isLoading,
    DashboardAnalytics? analytics,
    String? errorMessage,
    bool? isRestaurantNotFound,
    bool? isInsightsLoading,
    SalesInsightsData? salesInsights,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      analytics: analytics ?? this.analytics,
      errorMessage: errorMessage ?? this.errorMessage,
      isRestaurantNotFound: isRestaurantNotFound ?? this.isRestaurantNotFound,
      isInsightsLoading: isInsightsLoading ?? this.isInsightsLoading,
      salesInsights: salesInsights ?? this.salesInsights,
    );
  }
}
