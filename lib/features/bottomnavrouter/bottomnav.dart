import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sizer/sizer.dart';

import '../../core/constants/app_colors.dart';
import '../user/cart/cart_screen.dart';
import '../user/home/home_screen.dart';
import '../user/profile/profile_screen.dart';
import '../user/restaurant/menu_screen.dart';

// ─────────────────────────────────────────────────────────────
//  Nav item metadata
// ─────────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

const _navItems = [
  _NavItem(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'Home',
  ),
  _NavItem(
    icon: Icons.shopping_bag_outlined,
    activeIcon: Icons.shopping_bag_rounded,
    label: 'Cart',
  ),
  _NavItem(
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
    label: 'Profile',
  ),
];

// ─────────────────────────────────────────────────────────────
//  Shell widget
// ─────────────────────────────────────────────────────────────
class BottomNavScreen extends StatefulWidget {
  final int initialIndex;

  const BottomNavScreen({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  late int _selectedIndex;
  List<MenuItem> _cartItems = [];
  bool _showCart = false;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 1:
        if (_showCart && _cartItems.isNotEmpty) {
          return CartScreen(
            items: _cartItems,
            onBackPressed: () => setState(() => _showCart = false),
            onContinueShopping: () => setState(() => _showCart = false),
          );
        }
        return MenuScreen(
          onItemsSelected: (items) {
            setState(() {
              _cartItems = items;
              _showCart = true;
            });
          },
        );
      case 2:
        return const ProfileScreen();
      case 0:
      default:
        return HomeScreen(onProfileSelected: () => _selectTab(2));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: _buildCurrentScreen(),
      bottomNavigationBar: _FloatingNavBar(
        selectedIndex: _selectedIndex,
        onTap: _selectTab,
        isDark: isDark,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Floating nav bar shell
// ─────────────────────────────────────────────────────────────
class _FloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _FloatingNavBar({
    required this.selectedIndex,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.surface : AppColors.surfaceLight;

    return Container(
          margin: EdgeInsets.fromLTRB(5.w, 0, 5.w, 2.2.h),
          height: 8.h,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.25),
                blurRadius: 28,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.45 : 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final navWidth = constraints.maxWidth;
              final itemWidth = navWidth / _navItems.length;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Sliding glowing pill highlight
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeInOutCubicEmphasized,
                    left: selectedIndex * itemWidth + itemWidth * 0.12,
                    top: 0.9.h,
                    child: Container(
                      width: itemWidth * 0.76,
                      height: 5.8.h,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(
                          isDark ? 0.16 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.28),
                            blurRadius: 18,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Nav items row
                  Row(
                    children: List.generate(_navItems.length, (i) {
                      return SizedBox(
                        width: itemWidth,
                        height: 8.h,
                        child: _NavItemTile(
                          item: _navItems[i],
                          isSelected: selectedIndex == i,
                          isDark: isDark,
                          onTap: () => onTap(i),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        )
        .animate()
        .slideY(begin: 2.0, end: 0, duration: 520.ms, curve: Curves.easeOutBack)
        .fadeIn(duration: 420.ms);
  }
}

// ─────────────────────────────────────────────────────────────
//  Individual nav item tile
// ─────────────────────────────────────────────────────────────
class _NavItemTile extends StatefulWidget {
  final _NavItem item;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _NavItemTile({
    required this.item,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_NavItemTile> createState() => _NavItemTileState();
}

class _NavItemTileState extends State<_NavItemTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 130),
      lowerBound: 0.82,
      upperBound: 1.0,
      value: 1.0,
    );
    _scale = _scaleCtrl;
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  Future<void> _onTapDown(_) async {
    await _scaleCtrl.animateTo(0.82);
  }

  Future<void> _onTapUp(_) async {
    await _scaleCtrl.animateTo(1.0);
    widget.onTap();
  }

  Future<void> _onTapCancel() async {
    await _scaleCtrl.animateTo(1.0);
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.primary;
    final inactiveColor = widget.isDark
        ? AppColors.muted
        : AppColors.mutedLight;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (ctx, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with animated swap
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                widget.isSelected ? widget.item.activeIcon : widget.item.icon,
                key: ValueKey(widget.isSelected),
                color: widget.isSelected ? activeColor : inactiveColor,
                size: 2.7.h,
              ),
            ),

            SizedBox(height: 0.45.h),

            // Label with animated color & weight
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: widget.isSelected
                    ? FontWeight.w700
                    : FontWeight.w400,
                color: widget.isSelected ? activeColor : inactiveColor,
                letterSpacing: widget.isSelected ? 0.3 : 0,
              ),
              child: Text(widget.item.label),
            ),
          ],
        ),
      ),
    );
  }
}
