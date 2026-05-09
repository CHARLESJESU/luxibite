import 'dashboard_model.dart';

class DashboardState {
  final bool isLoading;
  final DashboardAnalytics? analytics;
  final String? errorMessage;
  final bool isRestaurantNotFound;

  const DashboardState({
    this.isLoading = false,
    this.analytics,
    this.errorMessage,
    this.isRestaurantNotFound = false,
  });

  DashboardState copyWith({
    bool? isLoading,
    DashboardAnalytics? analytics,
    String? errorMessage,
    bool? isRestaurantNotFound,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      analytics: analytics ?? this.analytics,
      errorMessage: errorMessage ?? this.errorMessage,
      isRestaurantNotFound: isRestaurantNotFound ?? this.isRestaurantNotFound,
    );
  }
}
