import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'package:myfutureapp/core/services/featureapiconnection/api_url.dart';
import 'package:flutter_animate/flutter_animate.dart';

// ── MenuItem Model ──────────────────────────────────────────────────────
class MenuItem {
  final String id;
  final String foodCode;
  final String name;
  final String description;
  final double price;
  final String category;
  final String? imageUrl;
  int quantity;

  MenuItem({
    required this.id,
    this.foodCode = '',
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.imageUrl,
    this.quantity = 0,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['foodid']?.toString() ?? json['id']?.toString() ?? '',
      foodCode: json['foodcode']?.toString() ?? json['foodCode']?.toString() ?? '',
      name: json['foodname'] ?? json['name'] ?? 'Unknown',
      description: json['fooddescription'] ?? json['description'] ?? '',
      price: (json['cost'] as num? ?? json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['foodcategory'] ?? json['category'] ?? 'Others',
      imageUrl: json['foodimage'] ?? json['imageUrl'],
      quantity: 0,
    );
  }
}

// ── Food Menu Provider ──────────────────────────────────────────────────
final foodMenuProvider = FutureProvider<List<MenuItem>>((ref) async {
  final dio = Dio();
  try {
    print('🔗 Fetching food menu from: ${ApiUrl.foodmenuUrl}');
    final response = await dio.get(ApiUrl.foodmenuUrl);
    print('✅ Response status: ${response.statusCode}');
    print('📦 Response data type: ${response.data.runtimeType}');
    
    if (response.statusCode == 200) {
      // Handle different API response structures
      List<dynamic> data = [];
      
      if (response.data is Map) {
        // Try different possible field names for the data array
        data = response.data['responseData'] ?? 
                response.data['data'] ?? 
                response.data['items'] ?? 
                response.data['menu'] ?? 
                [];
        print('✨ Using responseData field from response object');
      } else if (response.data is List) {
        // If response is directly a list
        data = response.data as List<dynamic>;
        print('✨ Using direct list from response');
      }
      
      if (data.isEmpty) {
        print('⚠️ No data found in response, using default items');
        return _getDefaultMenuItems();
      }
      
      final items = data.map((item) => MenuItem.fromJson(item as Map<String, dynamic>)).toList();
      print('✅ Successfully loaded ${items.length} menu items from API');
      return items;
    }
    
    print('❌ Unexpected status code: ${response.statusCode}');
    return _getDefaultMenuItems();
  } catch (e) {
    print('❌ Error fetching food menu: $e');
    print('⚠️ Using fallback default menu items');
    return _getDefaultMenuItems();
  }
});

// ── Default Menu Items (Fallback) ──────────────────────────────────────
List<MenuItem> _getDefaultMenuItems() {
  return [
    MenuItem(
      id: '1',
      foodCode: '1',
      name: 'Cheese Pizza',
      description: 'Fresh mozzarella, tomato sauce',
      price: 12.99,
      category: 'Pizza',
    ),
    MenuItem(
      id: '2',
      foodCode: '2',
      name: 'Margherita Pizza',
      description: 'Classic Italian pizza',
      price: 14.99,
      category: 'Pizza',
    ),
    MenuItem(
      id: '3',
      foodCode: '3',
      name: 'Pepperoni Pizza',
      description: 'Loaded with pepperoni',
      price: 15.99,
      category: 'Pizza',
    ),
    MenuItem(
      id: '4',
      foodCode: '4',
      name: 'Caesar Salad',
      description: 'Crisp romaine, parmesan',
      price: 9.99,
      category: 'Salads',
    ),
    MenuItem(
      id: '5',
      foodCode: '5',
      name: 'Greek Salad',
      description: 'Fresh vegetables, feta cheese',
      price: 10.99,
      category: 'Salads',
    ),
    MenuItem(
      id: '6',
      foodCode: '6',
      name: 'Coca Cola',
      description: 'Cold refreshing drink',
      price: 2.99,
      category: 'Drinks',
    ),
    MenuItem(
      id: '7',
      foodCode: '7',
      name: 'Orange Juice',
      description: 'Fresh orange juice',
      price: 3.99,
      category: 'Drinks',
    ),
    MenuItem(
      id: '8',
      foodCode: '8',
      name: 'Fettuccine Alfredo',
      description: 'Cream sauce pasta',
      price: 13.99,
      category: 'Pasta',
    ),
  ];
}

class MenuScreen extends ConsumerStatefulWidget {
  final Function(List<MenuItem>)? onItemsSelected;
  final VoidCallback? onBackPressed;

  const MenuScreen({
    Key? key,
    this.onItemsSelected,
    this.onBackPressed,
  }) : super(key: key);

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  late List<MenuItem> _selectedItems;
  String _selectedCategory = 'All';
  late List<MenuItem> _allMenuItems;

  @override
  void initState() {
    super.initState();
    _selectedItems = [];
    _allMenuItems = [];
  }

  List<MenuItem> _getFilteredItems(List<MenuItem> items) {
    if (_selectedCategory == 'All') {
      return items;
    }
    return items.where((item) => item.category == _selectedCategory).toList();
  }

  List<String> _getCategories(List<MenuItem> items) {
    final categories = <String>{'All'};
    for (var item in items) {
      categories.add(item.category);
    }
    return categories.toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final foodMenuAsync = ref.watch(foodMenuProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        leading: widget.onBackPressed != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: widget.onBackPressed,
              )
            : null,
        title: Text(
          'Menu',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: foodMenuAsync.when(
        data: (items) {
          _allMenuItems = items;
          final categories = _getCategories(items);
          final filteredItems = _getFilteredItems(items);

          return Column(
            children: [
              // ── Search Bar ──────────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.muted.withOpacity(0.2),
                    ),
                  ),
                  child: TextField(
                    style: textTheme.bodyLarge,
                    decoration: InputDecoration(
                      hintText: 'Search foods...',
                      hintStyle: textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.primary,
                        size: 6.w,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
              ),

              // ── Category Chips ──────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 5.w),
                child: Row(
                  children: categories
                      .map(
                        (category) => GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(right: 3.w),
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 1.h,
                            ),
                            decoration: BoxDecoration(
                              color: _selectedCategory == category
                                  ? AppColors.primary
                                  : theme.cardColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _selectedCategory == category
                                    ? AppColors.primary
                                    : AppColors.muted.withOpacity(0.2),
                              ),
                            ),
                            child: Text(
                              category,
                              style: textTheme.bodyMedium?.copyWith(
                                color: _selectedCategory == category
                                    ? AppColors.white
                                    : AppColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              SizedBox(height: 2.h),

              // ── Food Grid ───────────────────────────────────
              Expanded(
                child: filteredItems.isEmpty
                    ? Center(
                        child: Text(
                          'No items found',
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5.w,
                          vertical: 1.h,
                        ),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 4.w,
                          mainAxisSpacing: 3.h,
                        ),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          return _buildFoodCard(context, item);
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: AppColors.primary,
                size: 15.w,
              ),
              SizedBox(height: 2.h),
              Text(
                'Error loading menu',
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.muted,
                ),
              ),
              SizedBox(height: 2.h),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: () {
                  ref.refresh(foodMenuProvider);
                },
                child: Text(
                  'Retry',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _selectedItems.isNotEmpty
          ? Container(
              color: theme.cardColor,
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              child: SizedBox(
                width: double.infinity,
                height: 5.5.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 4,
                  ),
                  onPressed: () {
                    widget.onItemsSelected?.call(_selectedItems);
                  },
                  child: Text(
                    'View Cart (${_selectedItems.length} items)',
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildFoodCard(BuildContext context, MenuItem item) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (item.quantity > 0) {
            item.quantity--;
            if (item.quantity == 0) {
              _selectedItems.remove(item);
            }
          } else {
            item.quantity = 1;
            _selectedItems.add(item);
          }
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: item.quantity > 0
                ? AppColors.primary
                : AppColors.muted.withOpacity(0.2),
            width: item.quantity > 0 ? 2 : 1,
          ),
          boxShadow: item.quantity > 0
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.2),
                    blurRadius: 12,
                  )
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Food Image Placeholder ──────────────────────
            Container(
              height: 15.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Icon(
                Icons.restaurant_menu,
                color: AppColors.primary,
                size: 8.w,
              ),
            ),

            // ── Food Details ─────────────────────────────────
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(3.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10.sp,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                        fontSize: 8.sp,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${item.price.toStringAsFixed(2)}',
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        if (item.quantity > 0)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 2.w,
                              vertical: 0.5.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${item.quantity}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
