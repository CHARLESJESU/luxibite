import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/styles/logger.dart';
import 'menu_controller.dart';
import '../cart/cart_screen.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(menuControllerProvider.notifier).loadMenu();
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
    final state = ref.watch(menuControllerProvider);
    final controller = ref.read(menuControllerProvider.notifier);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text(
          'Menu',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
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
                              hintText: 'Search for your favorite dishes...',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Smart search',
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
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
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
                          ? Center(child: Text('No menu items'))
                          : GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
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

  Widget _buildFoodCard(BuildContext context, dynamic item, dynamic controller) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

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
                  ? Image.network(item.foodImage, fit: BoxFit.cover, width: double.infinity)
                  : Container(color: AppColors.primary.withOpacity(0.1)),
            ),
          ),
          SizedBox(height: 1.h),
          Text(item.foodName, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: 0.5.h),
          Text(item.foodCategory, style: textTheme.bodySmall?.copyWith(color: AppColors.muted)),
          SizedBox(height: 0.5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('₹${item.cost.toStringAsFixed(0)}', style: textTheme.titleMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  final menuItem = controller.toMenuItem(item);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CartScreen(items: [menuItem], onBackPressed: null, onContinueShopping: null),
                    ),
                  );
                },
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}