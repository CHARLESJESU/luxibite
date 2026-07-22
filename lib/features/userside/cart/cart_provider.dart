import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../menu/models/food_item.dart';

class CartState {
  final Map<String, int> itemCounts;
  final Map<String, FoodItem> items;

  const CartState({
    this.itemCounts = const <String, int>{},
    this.items = const <String, FoodItem>{},
  });

  int get totalCount => itemCounts.values.fold(0, (sum, qty) => sum + qty);
}

/// App-scoped cart. Lives above the screen tree so quantities survive
/// navigating away from and back to the menu screen.
class CartController extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  String keyFor(FoodItem item) {
    if (item.foodId > 0) return 'id:${item.foodId}';
    if (item.foodCode.trim().isNotEmpty) return 'code:${item.foodCode.trim()}';
    return 'fallback:${item.foodName}|${item.foodCategory}|${item.cost}|${item.foodImage}';
  }

  void add(FoodItem item) {
    final id = keyFor(item);
    final counts = Map<String, int>.from(state.itemCounts);
    final items = Map<String, FoodItem>.from(state.items);
    counts[id] = (counts[id] ?? 0) + 1;
    items[id] = item;
    state = CartState(itemCounts: counts, items: items);
  }

  void remove(FoodItem item) {
    final id = keyFor(item);
    final current = state.itemCounts[id] ?? 0;
    if (current <= 0) return;
    setQuantity(id, current - 1);
  }

  void setQuantity(String key, int quantity) {
    final counts = Map<String, int>.from(state.itemCounts);
    final items = Map<String, FoodItem>.from(state.items);
    if (quantity <= 0) {
      counts.remove(key);
      items.remove(key);
    } else {
      counts[key] = quantity;
    }
    state = CartState(itemCounts: counts, items: items);
  }

  void clear() => state = const CartState();
}

final cartProvider = NotifierProvider<CartController, CartState>(
  CartController.new,
);
