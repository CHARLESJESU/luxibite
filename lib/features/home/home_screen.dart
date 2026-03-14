import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/storage_service.dart';
import '../auth/auth_controller.dart';
import '../../gen/assets.gen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'profile_screen.dart';
import 'cart_screen.dart';
import '../restaurant/menu_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  List<MenuItem> _cartItems = [];
  bool _showCart = false;

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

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

    // Default: Home screen (index 0 and 1)
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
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
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.restaurant_menu,
                                  color: AppColors.primary,
                                  size: 6.w,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.appSubtitle,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: theme.brightness == Brightness.dark
                                          ? AppColors.white.withOpacity(0.7)
                                          : AppColors.textLight.withOpacity(
                                              0.54,
                                            ),
                                    ),
                                  ),
                                  Text(
                                    l10n.appTitle,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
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
                              backgroundColor: AppColors.primary.withOpacity(
                                0.15,
                              ),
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
                      .slideY(begin: -0.2, end: 0, curve: Curves.easeOutQuad)
                      .blurXY(begin: 10, end: 0),
                  SizedBox(height: 4.h),
                  // ── Search Bar ──────────────────────────────────────────
                  Container(
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: theme.brightness == Brightness.dark
                                  ? Colors.black.withOpacity(0.3)
                                  : Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: TextField(
                          style: textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: l10n.homeSearchHint,
                            hintStyle: textTheme.bodyMedium?.copyWith(
                              color: AppColors.muted,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: AppColors.primary,
                              size: 6.w,
                            ),
                            suffixIcon: Padding(
                              padding: EdgeInsets.all(1.2.h),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.tune,
                                  color: AppColors.white,
                                  size: 4.5.w,
                                ),
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 2.h),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(
                        delay: 100.ms,
                        duration: 600.ms,
                        curve: Curves.easeOutQuad,
                      )
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOutQuad)
                      .blurXY(begin: 10, end: 0),
                  SizedBox(height: 4.h),
                  // ── Promotion Banner ────────────────────────────────────
                  Container(
                        width: double.infinity,
                        height: 18.h,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -10.w,
                              top: -2.h,
                              child: Opacity(
                                opacity: 0.25,
                                child: Assets.food.southIndianThali
                                    .image(
                                      width: 50.w,
                                      height: 50.w,
                                      fit: BoxFit.contain,
                                    )
                                    .animate(
                                      onPlay: (controller) =>
                                          controller.repeat(reverse: true),
                                    )
                                    .scale(
                                      begin: const Offset(1, 1),
                                      end: const Offset(1.05, 1.05),
                                      duration: 2.seconds,
                                      curve: Curves.easeInOutSine,
                                    )
                                    .moveY(
                                      begin: -5,
                                      end: 5,
                                      duration: 2.seconds,
                                      curve: Curves.easeInOutSine,
                                    ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 5.w,
                                vertical: 2.h,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    l10n.homeBannerTitle,
                                    style: textTheme.titleLarge?.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    l10n.homeBannerSubtitle,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.white.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(
                        delay: 200.ms,
                        duration: 800.ms,
                        curve: Curves.easeOutQuad,
                      )
                      .slideX(begin: 0.1, end: 0, curve: Curves.easeOutQuad)
                      .blurXY(begin: 8, end: 0)
                      .shimmer(
                        delay: 1.5.seconds,
                        duration: 2.seconds,
                        color: Colors.white12,
                      ),
                  SizedBox(height: 4.h),
                  // ── Categories ──────────────────────────────────────────
                  _buildSectionHeader(context, l10n.homeCategories, () {})
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 600.ms)
                      .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
                  SizedBox(height: 2.h),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          [
                                _buildCategoryBadge(
                                  context,
                                  l10n.homeCatBurger,
                                  Icons.lunch_dining,
                                  true,
                                ),
                                _buildCategoryBadge(
                                  context,
                                  l10n.homeCatPizza,
                                  Icons.local_pizza,
                                  false,
                                ),
                                _buildCategoryBadge(
                                  context,
                                  l10n.homeCatDrink,
                                  Icons.local_bar,
                                  false,
                                ),
                                _buildCategoryBadge(
                                  context,
                                  l10n.homeCatSushi,
                                  Icons.set_meal,
                                  false,
                                ),
                                _buildCategoryBadge(
                                  context,
                                  l10n.homeCatPasta,
                                  Icons.restaurant,
                                  false,
                                ),
                              ]
                              .animate(interval: 80.ms)
                              .fadeIn(delay: 400.ms, duration: 600.ms)
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOutQuad,
                              )
                              .scale(
                                begin: const Offset(0.8, 0.8),
                                end: const Offset(1, 1),
                                curve: Curves.easeOutBack,
                              )
                              .blurXY(begin: 5, end: 0),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  // ── Popular Dishes ──────────────────────────────────────
                  _buildSectionHeader(context, l10n.homePopularDishes, () {})
                      .animate()
                      .fadeIn(delay: 500.ms, duration: 600.ms)
                      .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad),
                  SizedBox(height: 2.h),
                  SizedBox(
                    height: 32.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children:
                          [
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish1Name,
                                  l10n.homeDish1Category,
                                  "\$12.99",
                                  Assets.food.chettinadFishFry,
                                ),
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish2Name,
                                  l10n.homeDish2Category,
                                  "\$22.00",
                                  Assets.food.lambRagout,
                                ),
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish3Name,
                                  l10n.homeDish3Category,
                                  "\$14.50",
                                  Assets.food.cheeseMasalaDosa,
                                ),
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish4Name,
                                  l10n.homeDish4Category,
                                  "\$20.00",
                                  Assets.food.southIndianThali,
                                ),
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish5Name,
                                  l10n.homeDish5Category,
                                  "\$25.00",
                                  Assets.food.gourmetMeal,
                                ),
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish6Name,
                                  l10n.homeDish6Category,
                                  "\$16.00",
                                  Assets.food.paneerCurry,
                                ),
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish7Name,
                                  l10n.homeDish7Category,
                                  "\$10.00",
                                  Assets.food.idliVadaSambar1,
                                ),
                                _buildFoodCard(
                                  context,
                                  theme,
                                  l10n.homeDish8Name,
                                  l10n.homeDish8Category,
                                  "\$10.00",
                                  Assets.food.idliVadaSambar2,
                                ),
                              ]
                              .animate(interval: 100.ms)
                              .fadeIn(delay: 600.ms, duration: 800.ms)
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOutBack,
                              )
                              .scale(
                                begin: const Offset(0.9, 0.9),
                                end: const Offset(1, 1),
                                curve: Curves.easeOutBack,
                              )
                              .blurXY(begin: 5, end: 0),
                    ),
                  ),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ],
        ),
      ),
      // ── Bottom Navigation Bar ─────────────────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.cardColor,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.muted,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            // Reset cart view when navigating away from cart screen
            if (index != 2) {
              _showCart = false;
            }
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled, size: 7.w),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border_rounded, size: 7.w),
            label: 'Liked',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined, size: 7.w),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded, size: 7.w),
            label: 'Profile',
          ),
        ],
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
    showDialog(
      context: context,
      builder: (BuildContext context) {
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
              onPressed: () async {
                Navigator.pop(context);
                try {
                  // Clear storage and logout from auth controller
                  await ref.read(storageServiceProvider).delete();
                  ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/auth');
                  }
                } catch (e) {
                  // If storage deletion fails, still logout and navigate
                  ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/auth');
                  }
                }
              },
              child: Text(
                l10n.homeLogout,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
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

  // ── Food Card ───────────────────────────────────────────────────────────
  Widget _buildFoodCard(
    BuildContext context,
    ThemeData theme,
    String name,
    String category,
    String price,
    AssetGenImage image,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: 45.w,
      margin: EdgeInsets.only(right: 5.w),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? AppColors.surface
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              theme.brightness == Brightness.dark ? 0.3 : 0.1,
            ),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Center(
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child:
                    ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: image.image(
                            fit: BoxFit.cover,
                            width: 25.w,
                            height: 25.w,
                          ),
                        )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .rotate(
                          begin: -0.015,
                          end: 0.015,
                          duration: 4.seconds,
                          curve: Curves.easeInOutSine,
                        )
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.08, 1.08),
                          duration: 4.seconds,
                          curve: Curves.easeInOutSine,
                        ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: textTheme.bodyLarge?.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? AppColors.white
                          : AppColors.textLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.sp,
                    ),
                  ),
                  SizedBox(height: 0.4.h),
                  Text(
                    category,
                    style: textTheme.bodySmall?.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? AppColors.white.withOpacity(0.6)
                          : AppColors.mutedLight,
                      fontSize: 9.sp,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        style: textTheme.titleSmall?.copyWith(
                          color: theme.brightness == Brightness.dark
                              ? AppColors.white
                              : AppColors.textLight,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
                        ),
                      ),
                      Container(
                            padding: EdgeInsets.all(1.w),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add,
                              color: AppColors.white,
                              size: 4.w,
                            ),
                          )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scale(
                            begin: const Offset(1, 1),
                            end: const Offset(1.15, 1.15),
                            duration: 1.5.seconds,
                            curve: Curves.easeInOutSine,
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
