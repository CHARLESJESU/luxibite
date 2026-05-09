import 'models/order_analysis_model.dart';

class HomeState {
	final bool isLoading;
	final OrderAnalysisResponse? orderAnalysisData;
	final String? errorMessage;

	const HomeState({
		this.isLoading = false,
		this.orderAnalysisData,
		this.errorMessage,
	});

	HomeState copyWith({
		bool? isLoading,
		OrderAnalysisResponse? orderAnalysisData,
		String? errorMessage,
	}) {
		return HomeState(
			isLoading: isLoading ?? this.isLoading,
			orderAnalysisData: orderAnalysisData ?? this.orderAnalysisData,
			errorMessage: errorMessage,
		);
	}
}
