import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import '../../userside/menu/models/food_item.dart';
import 'menu_management_state.dart';

final menuManagementControllerProvider =
    NotifierProvider<MenuManagementController, MenuManagementState>(
  MenuManagementController.new,
);

class MenuManagementController extends Notifier<MenuManagementState> {
  @override
  MenuManagementState build() => const MenuManagementState();

  Future<String?> _resolveRestaurantCode() async {
    if (state.restaurantCode != null && state.restaurantCode!.isNotEmpty) {
      return state.restaurantCode;
    }
    final storage = ref.read(storageServiceProvider);
    final userData = await storage.get();
    final restaurantCode = (userData?['linkedrestaurantcode'] ??
            userData?['restaurantCode'] ??
            userData?['linkedRestaurantCode'])
        ?.toString();
    if (restaurantCode != null && restaurantCode.isNotEmpty) {
      state = state.copyWith(restaurantCode: restaurantCode);
    }
    return restaurantCode;
  }

  Future<void> loadItems() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final restaurantCode = await _resolveRestaurantCode();
      if (restaurantCode == null || restaurantCode.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Restaurant code not found. Please register or select a restaurant.',
        );
        return;
      }

      final api = ref.read(apiServiceProvider);
      final response = await api.getFoodMenu(restaurantCode: restaurantCode);

      List<dynamic> data = [];
      if (response.data is Map) {
        data = response.data['responseData'] ?? response.data['data'] ?? [];
      } else if (response.data is List) {
        data = response.data as List<dynamic>;
      }

      final items =
          data.map((e) => FoodItem.fromJson(e as Map<String, dynamic>)).toList();

      state = state.copyWith(isLoading: false, items: items);
    } catch (e) {
      appLogger.e('Error loading menu items: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An error occurred while loading menu items',
      );
    }
  }

  /// Returns true on success.
  Future<bool> addItem({
    required String foodname,
    required double cost,
    required String foodimage,
    required String modeoffood,
    required String foodcategory,
    required String fooddescription,
    required bool isAvailable,
  }) async {
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final restaurantCode = await _resolveRestaurantCode();
      if (restaurantCode == null || restaurantCode.isEmpty) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Restaurant code not found.',
        );
        return false;
      }
      final api = ref.read(apiServiceProvider);
      final response = await api.addFoodItem(
        foodname: foodname,
        cost: cost,
        foodimage: foodimage,
        modeoffood: modeoffood,
        foodcategory: foodcategory,
        fooddescription: fooddescription,
        isAvailable: isAvailable,
        restaurantCode: restaurantCode,
      );
      if (response.data != null && response.data['statusCode'] == '200') {
        state = state.copyWith(isSaving: false);
        await loadItems();
        return true;
      }
      state = state.copyWith(
        isSaving: false,
        errorMessage: response.data?['statusDescription'] ?? 'Failed to add item',
      );
      return false;
    } catch (e) {
      appLogger.e('Error adding food item: $e');
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'An error occurred while adding the item',
      );
      return false;
    }
  }

  Future<bool> editItem({
    required String foodCode,
    required String foodname,
    required double cost,
    required String foodimage,
    required String modeoffood,
    required String foodcategory,
    required String fooddescription,
    required bool isAvailable,
  }) async {
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final restaurantCode = await _resolveRestaurantCode();
      if (restaurantCode == null || restaurantCode.isEmpty) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Restaurant code not found.',
        );
        return false;
      }
      final api = ref.read(apiServiceProvider);
      final response = await api.editFoodItem(
        restaurantCode: restaurantCode,
        foodCode: foodCode,
        foodname: foodname,
        cost: cost,
        foodimage: foodimage,
        modeoffood: modeoffood,
        foodcategory: foodcategory,
        fooddescription: fooddescription,
        isAvailable: isAvailable,
      );
      if (response.data != null && response.data['statusCode'] == '200') {
        state = state.copyWith(isSaving: false);
        await loadItems();
        return true;
      }
      state = state.copyWith(
        isSaving: false,
        errorMessage: response.data?['statusDescription'] ?? 'Failed to update item',
      );
      return false;
    } catch (e) {
      appLogger.e('Error editing food item: $e');
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'An error occurred while updating the item',
      );
      return false;
    }
  }

  Future<bool> deleteItem(String foodCode) async {
    state = state.copyWith(isDeleting: true, errorMessage: null);
    try {
      final restaurantCode = await _resolveRestaurantCode();
      if (restaurantCode == null || restaurantCode.isEmpty) {
        state = state.copyWith(
          isDeleting: false,
          errorMessage: 'Restaurant code not found.',
        );
        return false;
      }
      final api = ref.read(apiServiceProvider);
      final response = await api.deleteFoodItem(
        restaurantCode: restaurantCode,
        foodCode: foodCode,
      );
      if (response.data != null && response.data['statusCode'] == '200') {
        state = state.copyWith(isDeleting: false);
        await loadItems();
        return true;
      }
      state = state.copyWith(
        isDeleting: false,
        errorMessage: response.data?['statusDescription'] ?? 'Failed to delete item',
      );
      return false;
    } catch (e) {
      appLogger.e('Error deleting food item: $e');
      state = state.copyWith(
        isDeleting: false,
        errorMessage: 'An error occurred while deleting the item',
      );
      return false;
    }
  }

  /// Returns the generated description, or null on failure.
  Future<String?> generateDescription({
    required String foodname,
    required String foodcategory,
    required String modeoffood,
  }) async {
    state = state.copyWith(isGeneratingDescription: true, errorMessage: null);
    try {
      final api = ref.read(apiServiceProvider);
      final response = await api.generateDescription(
        foodname: foodname,
        foodcategory: foodcategory,
        modeoffood: modeoffood,
      );
      state = state.copyWith(isGeneratingDescription: false);
      final generated = response.data?['generatedDescription'];
      if (generated != null && generated.toString().isNotEmpty) {
        return generated.toString();
      }
      state = state.copyWith(
        errorMessage: response.data?['message'] ?? 'Failed to generate description',
      );
      return null;
    } catch (e) {
      String msg = 'An error occurred while generating the description';
      if (e is DioException && e.response?.data is Map) {
        msg = e.response?.data['message'] ?? msg;
      }
      appLogger.e('Error generating description: $e');
      state = state.copyWith(isGeneratingDescription: false, errorMessage: msg);
      return null;
    }
  }
}
