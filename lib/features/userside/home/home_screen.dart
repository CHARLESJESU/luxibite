import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/styles/logger.dart';
import 'home_controller.dart';
import '../../auth/auth_controller.dart';
import '../../../gen/assets.gen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../profile/profile_screen.dart';
import '../cart/cart_screen.dart';
import '../restaurant/menu_screen.dart';
import 'user_chat_controller.dart';
import 'widgets/user_chat_bot.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  List<MenuItem> _cartItems = [];
  bool _showCart = false;
  bool _loadedOrderAnalysis = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loadedOrderAnalysis) {
        return;
      }
      _loadedOrderAnalysis = true;
      ref.read(homeControllerProvider.notifier).loadOrderAnalysis();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    // Watch home controller state for loading/error
    final homeState = ref.watch(homeControllerProvider);

    // Handle different screens based on _selectedIndex
    if (_selectedIndex == 3) {
      // Profile screen
      return ProfileScreen(
        onBackPressed: () => setState(() => _selectedIndex = 0),
      );
    }

    if (_selectedIndex == 2) {
      // Cart and Menu flow
      if (_showCart && _cartItems.isNotEmpty) {
        return CartScreen(
          items: _cartItems,
          onBackPressed: () => setState(() => _showCart = false),
          onContinueShopping: () => setState(() => _showCart = false),
        );
      } else {
        return MenuScreen(
          onItemsSelected: (items) {
            setState(() {
              _cartItems = items;
              _showCart = true;
            });
          },
          onBackPressed: () => setState(() => _selectedIndex = 0),
        );
      }
    }

    // Extract data from order analysis response
    final orderAnalysis = homeState.orderAnalysisData;
    final username = orderAnalysis?.username ?? l10n.homeGuest;
    final restaurantName =
        orderAnalysis?.connectedRestaurant.restaurantName ??
        l10n.homeRestaurant;
    final orderSummary = orderAnalysis?.orderSummary;
    final processingOrders = orderAnalysis?.processingOrders ?? [];
    final highlyOrderedFoods = orderAnalysis?.highlyOrderedFoods ?? [];
    final menuFoods = highlyOrderedFoods.length > 1
        ? highlyOrderedFoods.sublist(1)
        : []; // All except first
    final recommendedFood =
        orderAnalysis?.aiSuggestion.recommended.isNotEmpty == true
        ? orderAnalysis!.aiSuggestion.recommended.first
        : null;

    // Default: Home screen (index 0 and 1)
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: FloatingActionButton(
          onPressed: () => ref.read(userChatControllerProvider.notifier).toggleVisibility(),
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.auto_awesome, color: Colors.white),
        ).animate().scale(delay: 1.seconds).fadeIn(),
      ),
      body: SizedBox.expand(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SafeArea(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 2.h),
                      // ── App Header ──────────────────────────────────────────
                      Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(1.5.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(
                                        0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Image.asset(
                                      theme.brightness == Brightness.dark
                                          ? 'assets/logos/appdarkicon-removebg-preview.png'
                                          : 'assets/logos/appicon-removebg-preview.png',
                                      width: 7.w,
                                      height: 7.w,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) =>
                                          Icon(
                                        Icons.restaurant_menu,
                                        color: AppColors.primary,
                                        size: 6.w,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        restaurantName,
                                        style: textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                      SizedBox(height: 0.5.h),
                                      Text(
                                        l10n.homeHi + ' $username',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: AppColors.muted,
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => _showUserMenu(context, ref, l10n),
                                child: CircleAvatar(
                                  radius: 6.w,
                                  backgroundColor: AppColors.primary
                                      .withOpacity(0.15),
                                  child: Icon(
                                    Icons.person_pin,
                                    color: AppColors.primary,
                                    size: 7.w,
                                  ),
                                ),
                              ),
                            ],
                          )
                          .animate()
                          .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
                          .slideY(
                            begin: -0.2,
                            end: 0,
                            curve: Curves.easeOutQuad,
                          )
                          .blurXY(begin: 10, end: 0),
                      SizedBox(height: 4.h),

                      // ── Processing Orders ───────────────────────────────────
                      if (processingOrders.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                  l10n.homeProcessingOrders,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 200.ms, duration: 600.ms)
                                .slideX(
                                  begin: -0.1,
                                  end: 0,
                                  curve: Curves.easeOutQuad,
                                ),
                            SizedBox(height: 2.h),
                            ...processingOrders.map((order) {
                              return Container(
                                    margin: EdgeInsets.only(bottom: 2.h),
                                    padding: EdgeInsets.all(4.w),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.primaryDark,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primary.withOpacity(
                                            0.3,
                                          ),
                                          blurRadius: 15,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              l10n.homeOrderPrefix +
                                                  '${order.ordercode}',
                                              style: textTheme.bodyLarge
                                                  ?.copyWith(
                                                    color: AppColors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 3.w,
                                                vertical: 1.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.orange
                                                    .withOpacity(0.3),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                l10n.homeProcessing,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: Colors.orange[200],
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 1.5.h),
                                        Text(
                                          l10n.homeItemsPrefix +
                                              '${order.items}',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: AppColors.white.withOpacity(
                                              0.9,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 1.h),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '₹${order.totalAmount}',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    color: AppColors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            Text(
                                              '${order.createdTime}',
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                  .animate()
                                  .fadeIn(delay: 300.ms, duration: 600.ms)
                                  .slideX(
                                    begin: 0.1,
                                    end: 0,
                                    curve: Curves.easeOutQuad,
                                  );
                            }).toList(),
                            SizedBox(height: 2.h),
                          ],
                        ),
                      // ── Order Summary Stats ──────────────────────────────────
                      if (orderSummary != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                  l10n.homeOrderSummary,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 400.ms, duration: 600.ms)
                                .slideX(
                                  begin: -0.1,
                                  end: 0,
                                  curve: Curves.easeOutQuad,
                                ),
                            SizedBox(height: 2.h),
                            Row(
                              children: [
                                Expanded(
                                  child:
                                      _buildStatCard(
                                            context,
                                            l10n.homeTotalOrders,
                                            '${orderSummary.totalOrders}',
                                            Icons.shopping_bag,
                                            Colors.blue,
                                          )
                                          .animate()
                                          .fadeIn(
                                            delay: 450.ms,
                                            duration: 600.ms,
                                          )
                                          .slideY(begin: 0.2, end: 0),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child:
                                      _buildStatCard(
                                            context,
                                            l10n.homeTotalSpent,
                                            '₹${orderSummary.totalSpent}',
                                            Icons.attach_money,
                                            Colors.green,
                                          )
                                          .animate()
                                          .fadeIn(
                                            delay: 500.ms,
                                            duration: 600.ms,
                                          )
                                          .slideY(begin: 0.2, end: 0),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            Row(
                              children: [
                                Expanded(
                                  child:
                                      _buildStatCard(
                                            context,
                                            l10n.homeDelivered,
                                            '${orderSummary.deliveredCount}',
                                            Icons.done_all,
                                            Colors.teal,
                                          )
                                          .animate()
                                          .fadeIn(
                                            delay: 550.ms,
                                            duration: 600.ms,
                                          )
                                          .slideY(begin: 0.2, end: 0),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child:
                                      _buildStatCard(
                                            context,
                                            l10n.homeProcessing,
                                            '${orderSummary.processingCount}',
                                            Icons.hourglass_bottom,
                                            Colors.orange,
                                          )
                                          .animate()
                                          .fadeIn(
                                            delay: 600.ms,
                                            duration: 600.ms,
                                          )
                                          .slideY(begin: 0.2, end: 0),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child:
                                      _buildStatCard(
                                            context,
                                            l10n.homeCancelled,
                                            '${orderSummary.cancelledCount}',
                                            Icons.close,
                                            Colors.red,
                                          )
                                          .animate()
                                          .fadeIn(
                                            delay: 650.ms,
                                            duration: 600.ms,
                                          )
                                          .slideY(begin: 0.2, end: 0),
                                ),
                              ],
                            ),
                            SizedBox(height: 4.h),
                          ],
                        ),
                      // ── Recommended Food ────────────────────────────────────
                      if (recommendedFood != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                  l10n.homeRecommended,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 700.ms, duration: 600.ms)
                                .slideX(
                                  begin: -0.1,
                                  end: 0,
                                  curve: Curves.easeOutQuad,
                                ),
                            SizedBox(height: 2.h),
                            Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: _cardDecoration(context),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(15),
                                        child: Image.network(
                                          recommendedFood.foodimage,
                                          height: 20.h,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  height: 20.h,
                                                  color: AppColors.primary
                                                      .withOpacity(0.1),
                                                  child: Center(
                                                    child: Icon(
                                                      Icons.image_not_supported,
                                                      color: AppColors.primary,
                                                      size: 10.w,
                                                    ),
                                                  ),
                                                );
                                              },
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        recommendedFood.foodname,
                                        style: textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                      SizedBox(height: 0.5.h),
                                      Text(
                                        recommendedFood.fooddescription,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: AppColors.muted,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 1.5.h),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '₹${recommendedFood.cost}',
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.primary,
                                                ),
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 3.w,
                                              vertical: 1.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              l10n.homeAdd,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 750.ms, duration: 600.ms)
                                .slideY(begin: 0.2, end: 0),
                            SizedBox(height: 4.h),
                          ],
                        ),
                      // ── Menu Dishes ────────────────────────────────────────
                      if (highlyOrderedFoods.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                  l10n.homeTopMenuItem,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 800.ms, duration: 600.ms)
                                .slideX(
                                  begin: -0.1,
                                  end: 0,
                                  curve: Curves.easeOutQuad,
                                ),
                            SizedBox(height: 2.h),
                            _buildMenuCard(
                                  context,
                                  theme,
                                  highlyOrderedFoods[0].foodname,
                                  highlyOrderedFoods[0].foodcategory,
                                  '₹${highlyOrderedFoods[0].cost}',
                                  highlyOrderedFoods[0].totalOrdered,
                                )
                                .animate()
                                .fadeIn(delay: 850.ms, duration: 600.ms)
                                .slideY(begin: 0.2, end: 0),
                            SizedBox(height: 4.h),
                          ],
                        ),
                      // ── More Menu Items (except first) ─────────────────────
                      if (menuFoods.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                  l10n.homeMoreMenuItems,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 900.ms, duration: 600.ms)
                                .slideX(
                                  begin: -0.1,
                                  end: 0,
                                  curve: Curves.easeOutQuad,
                                ),
                            SizedBox(height: 2.h),
                            ...menuFoods.asMap().entries.map((entry) {
                              final index = entry.key;
                              final food = entry.value;
                              return Container(
                                    margin: EdgeInsets.only(bottom: 2.h),
                                    padding: EdgeInsets.all(3.w),
                                    decoration: _cardDecoration(
                                      context,
                                      radius: 15,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 15.w,
                                          height: 15.w,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.fastfood,
                                            color: AppColors.primary,
                                            size: 6.w,
                                          ),
                                        ),
                                        SizedBox(width: 3.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                food.foodname,
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              SizedBox(height: 0.5.h),
                                              Text(
                                                food.foodcategory,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: AppColors.muted,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 2.w),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '₹${food.cost}',
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.primary,
                                                  ),
                                            ),
                                            SizedBox(height: 1.h),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 3.w,
                                                vertical: 0.8.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                l10n.homeAdd,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: AppColors.white,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                  .animate()
                                  .fadeIn(
                                    delay: (950 + index * 50).toDouble().ms,
                                    duration: 600.ms,
                                  )
                                  .slideY(begin: 0.2, end: 0);
                            }).toList(),
                            SizedBox(height: 4.h),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Error banner
          if (homeState.errorMessage != null && !homeState.isLoading)
            Positioned(
              top: 2.h,
              left: 2.w,
              right: 2.w,
              child: Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  border: Border.all(color: Colors.red[400]!, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red[400],
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        homeState.errorMessage ?? l10n.homeError,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.red[400],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => ref
                          .read(homeControllerProvider.notifier)
                          .refreshOrderAnalysis(),
                      child: Icon(
                        Icons.refresh,
                        color: Colors.red[400],
                        size: 5.w,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // AI Chat Bot Overlay
          const UserChatBot(),
          // Loading overlay - ensured full screen coverage and perfect centering
          if (homeState.isLoading)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black.withOpacity(0.55),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Center(
                  child: Container(
                    width: 75.w,
                    padding: const EdgeInsets.all(24),
                    decoration: _cardDecoration(context, radius: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Flexible(
                          child: Text(
                            l10n.homeLoadingOrders,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── User Menu Bottom Sheet ──────────────────────────────────────────────
  void _showUserMenu(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        final textTheme = theme.textTheme;
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 10.w,
                height: 0.5.h,
                margin: EdgeInsets.symmetric(vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: AppColors.muted.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.person,
                    color: AppColors.primary,
                    size: 5.w,
                  ),
                ),
                title: Text(
                  l10n.homeProfile,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 3);
                },
              ),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.settings,
                    color: AppColors.primary,
                    size: 5.w,
                  ),
                ),
                title: Text(
                  l10n.homeSettings,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/settings');
                },
              ),
              Divider(
                indent: 5.w,
                endIndent: 5.w,
                color: AppColors.muted.withOpacity(0.2),
              ),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.logout, color: Colors.red[400], size: 5.w),
                ),
                title: Text(
                  l10n.homeLogout,
                  style: textTheme.bodyLarge?.copyWith(
                    color: Colors.red[400],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _handleLogout(context, ref, l10n);
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  // ── Logout Dialog ───────────────────────────────────────────────────────
  void _handleLogout(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    bool isLoggingOut = false;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setDialogState) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            l10n.homeConfirmLogoutTitle,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Text(
            l10n.homeConfirmLogoutMessage,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.homeCancel,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: isLoggingOut
                  ? null
                  : () async {
                      setDialogState(() => isLoggingOut = true);
                      try {
                        // Clear storage and logout from auth controller
                        await ref.read(storageServiceProvider).delete();
                        ref.read(authControllerProvider.notifier).logout();
                      } catch (e) {
                        // If storage deletion fails, still logout and navigate
                        ref.read(authControllerProvider.notifier).logout();
                      } finally {
                        if (context.mounted) {
                          Navigator.pop(context);
                          context.go('/auth');
                        }
                      }
                    },
              child: isLoggingOut
                  ? SizedBox(
                      width: 4.w,
                      height: 4.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      l10n.homeLogout,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        );
        });
      },
    );
  }

  // ── Section Header ──────────────────────────────────────────────────────
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    VoidCallback onSeeAll,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          child: Text(
            l10n.homeSeeAll,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ── Category Badge ──────────────────────────────────────────────────────
  Widget _buildCategoryBadge(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
          margin: EdgeInsets.only(right: 4.w),
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.muted.withOpacity(0.3),
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.white : AppColors.muted,
                size: 4.5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  color: isSelected ? AppColors.white : AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        )
        .animate(target: isSelected ? 1 : 0)
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.05, 1.05),
          duration: 300.ms,
          curve: Curves.easeOutBack,
        )
        .shimmer(duration: 2.seconds, color: Colors.white24)
        .tint(color: AppColors.primary.withOpacity(0.1));
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 20}) {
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
          color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
          blurRadius: 15,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // ── Helper: Stat Card ──────────────────────────────────────────────────
  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 6.w),
          SizedBox(height: 1.h),
          Text(
            value,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: color.withOpacity(0.8)),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── Helper: Menu Food Card ─────────────────────────────────────────────
  Widget _buildMenuCard(
    BuildContext context,
    ThemeData theme,
    String name,
    String category,
    String price,
    int totalOrdered,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 15.h,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.restaurant_menu,
              color: AppColors.primary,
              size: 12.w,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            name,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            category,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.muted,
              fontSize: 10.sp,
            ),
          ),
          SizedBox(height: 1.5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    price,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    'Ordered $totalOrdered times',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppLocalizations.of(context)!.homeAdd,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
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
