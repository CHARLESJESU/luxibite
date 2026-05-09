import '../../../core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/styles/logger.dart';
import 'menu_controller.dart' as menu;
import 'models/food_item.dart';
import '../restaurant/menu_screen.dart' show MenuItem;
import '../cart/cart_screen.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, int> _itemCounts = <String, int>{};
  final Map<String, FoodItem> _selectedFoodItems = <String, FoodItem>{};

  String _itemKey(FoodItem item) {
    if (item.foodId > 0) return 'id:${item.foodId}';
    if (item.foodCode.trim().isNotEmpty) return 'code:${item.foodCode.trim()}';
    return 'fallback:${item.foodName}|${item.foodCategory}|${item.cost}|${item.foodImage}';
  }

  int get _totalSelectedCount =>
      _itemCounts.values.fold(0, (sum, qty) => sum + qty);

  void _addToBucket(FoodItem item) {
    final itemId = _itemKey(item);
    setState(() {
      _itemCounts[itemId] = (_itemCounts[itemId] ?? 0) + 1;
      _selectedFoodItems[itemId] = item;
    });
  }

  int _quantityForItem(FoodItem item) {
    return _itemCounts[_itemKey(item)] ?? 0;
  }

  List<MenuItem> _buildCartItems(menu.MenuController controller) {
    final cartItems = <MenuItem>[];
    _itemCounts.forEach((id, qty) {
      if (qty <= 0) return;
      final foodItem = _selectedFoodItems[id];
      if (foodItem == null) return;
      final menuItem = controller.toMenuItem(foodItem);
      menuItem.quantity = qty;
      cartItems.add(menuItem);
    });
    return cartItems;
  }

  void _openOrderSummary(menu.MenuController controller) {
    if (_totalSelectedCount == 0) return;

    final cartItems = _buildCartItems(controller);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartScreen(
          items: cartItems,
          onBackPressed: () => Navigator.pop(context),
          onContinueShopping: () => Navigator.pop(context),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(menu.menuControllerProvider.notifier).loadMenu();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final state = ref.watch(menu.menuControllerProvider);
    final controller = ref.read(menu.menuControllerProvider.notifier);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.menuTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _totalSelectedCount > 0
            ? () => _openOrderSummary(controller)
            : null,
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.shopping_basket_rounded),
            if (_totalSelectedCount > 0)
              Positioned(
                right: -8,
                top: -8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Text(
                    '$_totalSelectedCount',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        label: Text(
          _totalSelectedCount > 0
              ? AppLocalizations.of(context)!.menuBucket
              : AppLocalizations.of(context)!.menuBucketEmpty,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          children: [
            // Search + Smart button + Category filter
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => controller.setQuery(v),
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(
                                context,
                              )!.menuSearchHint,
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: AppLocalizations.of(
                            context,
                          )!.menuSmartSearch,
                          onPressed: () async {
                            final q = _searchController.text.trim();
                            if (q.isEmpty) return;
                            try {
                              await controller.smartSearch(q);
                            } catch (e) {
                              appLogger.e('Smart search failed', error: e);
                            }
                          },
                          icon: state.isSmartSearching
                              ? const CircularProgressIndicator()
                              : const Icon(Icons.auto_awesome),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                // Category filter
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.selectedCategory,
                      items: state.categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) => controller.setCategory(v ?? 'All'),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            // Content
            Expanded(
              child: state.isLoading
                  ? Center(child: CircularProgressIndicator())
                  : state.errorMessage != null
                  ? Center(child: Text(state.errorMessage!))
                  : state.filteredItems.isEmpty
                  ? Center(
                      child: Text(AppLocalizations.of(context)!.menuNoItems),
                    )
                  : GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.7,
                        crossAxisSpacing: 3.w,
                        mainAxisSpacing: 3.w,
                      ),
                      itemCount: state.filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = state.filteredItems[index];
                        return _buildFoodCard(context, item, controller);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodCard(
    BuildContext context,
    FoodItem item,
    menu.MenuController controller,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final quantity = _quantityForItem(item);

    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: item.foodImage.isNotEmpty
                  ? Image.network(
                      item.foodImage,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    )
                  : Container(color: AppColors.primary.withOpacity(0.1)),
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            item.foodName,
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 0.5.h),
          Text(
            item.foodCategory,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
          SizedBox(height: 0.5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${item.cost.toStringAsFixed(0)}',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  minimumSize: Size(28.w, 4.8.h),
                ),
                onPressed: () {
                  _addToBucket(item);
                },
                icon: Icon(
                  quantity > 0
                      ? Icons.shopping_basket_outlined
                      : Icons.add_shopping_cart,
                  size: 16,
                ),
                label: Text(
                  quantity > 0
                      ? '$quantity taken'
                      : AppLocalizations.of(context)!.homeAdd,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
