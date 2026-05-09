import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/featureapiconnection/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'menu_state.dart';
import 'models/food_item.dart';
import '../restaurant/menu_screen.dart' show MenuItem;

final menuControllerProvider =
    NotifierProvider<MenuController, MenuState>(MenuController.new);

class MenuController extends Notifier<MenuState> {
  @override
  MenuState build() => const MenuState();

  Future<void> loadMenu({bool forceRefresh = false}) async {
    if (!forceRefresh && state.items.isNotEmpty && !state.isLoading) {
      appLogger.d('Using existing menu items from state');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final storage = ref.read(storageServiceProvider);
      final userData = await storage.get();
      final restaurantCode = (userData?['linkedrestaurantcode'] ?? userData?['restaurantCode'] ?? userData?['linkedRestaurantCode'])?.toString();

      if (restaurantCode == null || restaurantCode.isEmpty) {
        state = state.copyWith(
            isLoading: false, errorMessage: 'No restaurant code in storage');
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

      final items = data.map((e) => FoodItem.fromJson(e as Map<String, dynamic>)).toList();

      // derive categories
      final categories = <String>{'All'};
      for (var it in items) categories.add(it.foodCategory);

      state = state.copyWith(
        isLoading: false,
        items: items,
        categories: categories.toList(),
      );
    } catch (e) {
      String msg = e.toString();
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) msg = data['message'];
      }
      appLogger.e('Menu load error', error: e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<void> smartSearch(String query) async {
    state = state.copyWith(isSmartSearching: true, query: query);
    try {
      final storage = ref.read(storageServiceProvider);
      final userData = await storage.get();
      final restaurantCode = (userData?['linkedrestaurantcode'] ?? userData?['restaurantCode'] ?? userData?['linkedRestaurantCode'])?.toString();
      if (restaurantCode == null || restaurantCode.isEmpty) {
        state = state.copyWith(
            isSmartSearching: false, errorMessage: 'No restaurant code');
        return;
      }

      final api = ref.read(apiServiceProvider);
      final response = await api.postSmartSearch(
          restaurantCode: restaurantCode, query: query);

      List<dynamic> data = [];
      if (response.data is Map) {
        data = response.data['results'] ?? response.data['responseData'] ?? [];
      } else if (response.data is List) {
        data = response.data as List<dynamic>;
      }

      final items = data.map((e) => FoodItem.fromJson(e as Map<String, dynamic>)).toList();

      state = state.copyWith(isSmartSearching: false, items: items, query: '');
    } catch (e) {
      appLogger.e('Smart search failed', error: e);
      state = state.copyWith(isSmartSearching: false, errorMessage: e.toString());
    }
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setQuery(String q) {
    state = state.copyWith(query: q);
  }

  /// Convert FoodItem to MenuItem used by CartScreen
  MenuItem toMenuItem(FoodItem f) {
    return MenuItem(
      id: f.foodId.toString(),
      foodCode: f.foodCode,
      name: f.foodName,
      description: f.foodDescription,
      price: f.cost.toDouble(),
      category: f.foodCategory,
      imageUrl: f.foodImage.isEmpty ? null : f.foodImage,
    );
  }
}
