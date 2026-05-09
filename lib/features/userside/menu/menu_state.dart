import 'package:collection/collection.dart';
import 'models/food_item.dart';

class MenuState {
  final bool isLoading;
  final String? errorMessage;
  final List<FoodItem> items;
  final List<String> categories;
  final String selectedCategory;
  final String query;
  final bool isSmartSearching;

  const MenuState({
    this.isLoading = false,
    this.errorMessage,
    this.items = const [],
    this.categories = const [],
    this.selectedCategory = 'All',
    this.query = '',
    this.isSmartSearching = false,
  });

  MenuState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<FoodItem>? items,
    List<String>? categories,
    String? selectedCategory,
    String? query,
    bool? isSmartSearching,
  }) {
    return MenuState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      items: items ?? this.items,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      query: query ?? this.query,
      isSmartSearching: isSmartSearching ?? this.isSmartSearching,
    );
  }

  List<FoodItem> get filteredItems {
    var list = items;
    if (selectedCategory != 'All') {
      list = list.where((i) => i.foodCategory == selectedCategory).toList();
    }
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list
          .where((i) =>
              i.foodName.toLowerCase().contains(q) ||
              i.foodDescription.toLowerCase().contains(q) ||
              i.foodCategory.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }
}
