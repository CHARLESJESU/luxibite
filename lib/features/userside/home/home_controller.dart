import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'models/order_analysis_model.dart';
import 'home_state.dart';

final homeControllerProvider =
		NotifierProvider<HomeController, HomeState>(HomeController.new);

/// All restaurants available to link, for the home-header switcher dropdown.
final allRestaurantsProvider = FutureProvider<List<dynamic>>((ref) async {
	final api = ref.read(apiServiceProvider);
	final response = await api.getAdminRestaurantDetails();
	final data = response.data?['responseData'] ?? response.data;
	return data is List ? data : <dynamic>[];
});

class HomeController extends Notifier<HomeState> {
	@override
	HomeState build() {
		return const HomeState();
	}

	Future<void> loadOrderAnalysis({bool forceRefresh = false}) async {
		if (!forceRefresh && state.orderAnalysisData != null && !state.isLoading) {
			appLogger.d('Using cached home state from Riverpod');
			return;
		}

		state = state.copyWith(isLoading: true, errorMessage: null);
		try {
			final storageService = ref.read(storageServiceProvider);
			final usercode = await storageService.getUserCode();

			if (usercode == null || usercode.isEmpty) {
				state = state.copyWith(
					isLoading: false,
					errorMessage: 'No usercode found in storage',
				);
				return;
			}

			final apiService = ref.read(apiServiceProvider);
			final response = await apiService.getOrderAnalysis(usercode: usercode);

			appLogger.d('Order Analysis Response: ${response.data}');

			// Parse the response into the OrderAnalysisResponse model
			final orderAnalysis = OrderAnalysisResponse.fromJson(response.data);

			state = state.copyWith(
				isLoading: false,
				orderAnalysisData: orderAnalysis,
			);
		} catch (e) {
			String errorMessage = e.toString();
			if (e is DioException) {
				final data = e.response?.data;
				if (data is Map && data['message'] != null) {
					errorMessage = data['message'].toString();
				}
			}

			appLogger.e('Order Analysis Error', error: e);

			state = state.copyWith(
				isLoading: false,
				errorMessage: errorMessage,
			);
		}
	}

	Future<void> refreshOrderAnalysis() {
		return loadOrderAnalysis(forceRefresh: true);
	}

	/// Switch the linked restaurant: persists locally + server-side, then
	/// reloads home data so the whole app reflects the new restaurant.
	Future<void> switchRestaurant(String restaurantCode) async {
		final storage = ref.read(storageServiceProvider);
		final map = await storage.get() ?? <String, dynamic>{};
		map['linkedrestaurantcode'] = restaurantCode;
		await storage.save(map);

		try {
			final userCode = await storage.getUserCode();
			if (userCode != null && userCode.isNotEmpty) {
				final api = ref.read(apiServiceProvider);
				await api.updateLinkedRestaurantCode(
					userCode: userCode,
					restaurantCode: restaurantCode,
				);
			}
		} catch (e) {
			appLogger.e('Error switching restaurant on server', error: e);
		}

		await loadOrderAnalysis(forceRefresh: true);
	}
}
