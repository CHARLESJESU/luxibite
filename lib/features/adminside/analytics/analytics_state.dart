import '../dashboard/dashboard_model.dart';

class AnalyticsState {
  final bool isLoading;
  final DashboardAnalytics? analytics;
  final String? errorMessage;

  const AnalyticsState({
    this.isLoading = false,
    this.analytics,
    this.errorMessage,
  });

  AnalyticsState copyWith({
    bool? isLoading,
    DashboardAnalytics? analytics,
    String? errorMessage,
  }) {
    return AnalyticsState(
      isLoading: isLoading ?? this.isLoading,
      analytics: analytics ?? this.analytics,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
