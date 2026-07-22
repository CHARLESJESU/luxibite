import '../../../core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/styles/logger.dart';
import '../../../core/widgets/app_loader.dart';
import 'menu_controller.dart' as menu;
import 'models/food_item.dart';
import '../restaurant/menu_screen.dart' show MenuItem;
import '../cart/cart_screen.dart';
import '../cart/cart_provider.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, String> _cartIdToKey = <String, String>{};

  List<MenuItem> _buildCartItems(menu.MenuController controller) {
    final cart = ref.read(cartProvider);
    final cartItems = <MenuItem>[];
    _cartIdToKey.clear();
    cart.itemCounts.forEach((id, qty) {
      if (qty <= 0) return;
      final foodItem = cart.items[id];
      if (foodItem == null) return;
      final menuItem = controller.toMenuItem(foodItem);
      menuItem.quantity = qty;
      cartItems.add(menuItem);
      _cartIdToKey[menuItem.id] = id;
    });
    return cartItems;
  }

  void _syncCartQuantity(MenuItem item, int newQuantity) {
    final key = _cartIdToKey[item.id];
    if (key == null) return;
    ref.read(cartProvider.notifier).setQuantity(key, newQuantity);
  }

  void _syncCartCleared() {
    ref.read(cartProvider.notifier).clear();
  }

  void _openOrderSummary(menu.MenuController controller) {
    if (ref.read(cartProvider).totalCount == 0) return;

    final cartItems = _buildCartItems(controller);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartScreen(
          items: cartItems,
          onBackPressed: () => Navigator.pop(context),
          onContinueShopping: () => Navigator.pop(context),
          onQuantityChanged: _syncCartQuantity,
          onCartCleared: _syncCartCleared,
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
    final cart = ref.watch(cartProvider);
    final totalSelectedCount = cart.totalCount;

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
        onPressed: totalSelectedCount > 0
            ? () => _openOrderSummary(controller)
            : null,
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.shopping_basket_rounded),
            if (totalSelectedCount > 0)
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
                    '$totalSelectedCount',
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
          totalSelectedCount > 0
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
                    height: 6.h,
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    decoration: _cardDecoration(context, radius: 12),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: AppColors.muted, size: 5.w),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => controller.setQuery(v),
                            style: textTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(
                                context,
                              )!.menuSearchHint,
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                color: AppColors.muted,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 11.w,
                          height: 11.w,
                          child: IconButton(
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
                                ? SizedBox(
                                    width: 4.w,
                                    height: 4.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.primary,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                // Category filter
                Container(
                  height: 6.h,
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  decoration: _cardDecoration(context, radius: 12),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.selectedCategory,
                      style: textTheme.bodyMedium,
                      dropdownColor: theme.cardColor,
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
                  ? const AppLoader()
                  : state.errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppColors.primary,
                            size: 12.w,
                          ),
                          SizedBox(height: 1.5.h),
                          Text(
                            state.errorMessage!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.muted,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : state.filteredItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            color: AppColors.muted,
                            size: 12.w,
                          ),
                          SizedBox(height: 1.5.h),
                          Text(
                            AppLocalizations.of(context)!.menuNoItems,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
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
    final cartNotifier = ref.read(cartProvider.notifier);
    final quantity =
        ref.watch(cartProvider).itemCounts[cartNotifier.keyFor(item)] ?? 0;

    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: _cardDecoration(context, radius: 12),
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
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.primary.withOpacity(0.1),
                        child: Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: AppColors.primary,
                            size: 8.w,
                          ),
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.primary.withOpacity(0.1),
                      child: Center(
                        child: Icon(
                          Icons.restaurant_menu,
                          color: AppColors.primary,
                          size: 8.w,
                        ),
                      ),
                    ),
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
              quantity > 0
                  ? Container(
                      height: 4.8.h,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.remove,
                              color: Colors.white,
                              size: 16,
                            ),
                            onPressed: () => cartNotifier.remove(item),
                          ),
                          SizedBox(
                            width: 7.w,
                            child: Text(
                              '$quantity',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 16,
                            ),
                            onPressed: () => cartNotifier.add(item),
                          ),
                        ],
                      ),
                    )
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        minimumSize: Size(28.w, 4.8.h),
                      ),
                      onPressed: () => cartNotifier.add(item),
                      icon: const Icon(Icons.add_shopping_cart, size: 16),
                      label: Text(
                        AppLocalizations.of(context)!.homeAdd,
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

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 15}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: isDark
          ? null
          : Border.all(color: AppColors.borderLight, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
