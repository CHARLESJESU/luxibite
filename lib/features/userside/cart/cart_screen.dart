import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'checkout_screen.dart';
import '../restaurant/menu_screen.dart';

class CartScreen extends ConsumerStatefulWidget {
  final List<MenuItem> items;
  final VoidCallback? onBackPressed;
  final VoidCallback? onContinueShopping;

  const CartScreen({
    Key? key,
    required this.items,
    this.onBackPressed,
    this.onContinueShopping,
  }) : super(key: key);

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  late List<MenuItem> _cartItems;

  @override
  void initState() {
    super.initState();
    _cartItems = List.from(widget.items);
  }

  double getSubtotal() {
    return _cartItems.fold(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  double getDeliveryFee() {
    return 5.0;
  }

  double getTotal() {
    return getSubtotal() + getDeliveryFee();
  }

  void _updateItemQuantity(MenuItem item, int newQuantity) {
    setState(() {
      if (newQuantity <= 0) {
        _cartItems.removeWhere((i) => i.id == item.id);
      } else {
        final index = _cartItems.indexWhere((i) => i.id == item.id);
        if (index >= 0) {
          _cartItems[index].quantity = newQuantity;
        }
      }
    });
  }

  Future<void> _confirmAndClearCart() async {
    if (_cartItems.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final textTheme = theme.textTheme;

        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            l10n.cartClearTitle,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Text(l10n.cartClearMessage, style: textTheme.bodyMedium),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cartCancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.cartClear),
            ),
          ],
        );
      },
    );

    if (shouldClear == true) {
      setState(() {
        _cartItems.clear();
      });
    }
  }

  Future<void> _openCheckout() async {
    if (_cartItems.isEmpty) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(items: List<MenuItem>.from(_cartItems)),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        _cartItems.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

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
          l10n.cartOrderSummary,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          if (_cartItems.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red[400]),
              onPressed: _confirmAndClearCart,
            ),
        ],
      ),
      body: _cartItems.isEmpty
          ? _buildEmptyCart(context, l10n)
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.w,
                      vertical: 2.h,
                    ),
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      return _buildCartItem(context, item);
                    },
                  ),
                ),
                _buildOrderSummary(context, textTheme),
                Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 5.w,
                        vertical: 2.h,
                      ),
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
                          onPressed: _openCheckout,
                          child: Text(
                            l10n.cartPlaceOrder,
                            style: textTheme.bodyLarge?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
                    .slideY(begin: 0.2, end: 0, curve: Curves.easeOutQuad),
              ],
            ),
    );
  }

  Widget _buildEmptyCart(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
                width: 25.w,
                height: 25.w,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 12.w,
                  color: AppColors.primary,
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
                duration: 2.seconds,
                curve: Curves.easeInOutSine,
              ),
          SizedBox(height: 3.h),
          Text(
            l10n.cartEmptyTitle,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 1.h),
          Text(
            l10n.cartEmptyDesc,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          SizedBox(height: 4.h),
          SizedBox(
            width: 60.w,
            height: 5.5.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 4,
              ),
              onPressed: widget.onContinueShopping,
              child: Text(
                l10n.cartContinueShopping,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, MenuItem item) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.muted.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.restaurant_menu,
              color: AppColors.primary,
              size: 8.w,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  item.category,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                SizedBox(height: 1.h),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => _updateItemQuantity(item, item.quantity - 1),
              ),
              Text(
                item.quantity.toString(),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _updateItemQuantity(item, item.quantity + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context, TextTheme textTheme) {
    return Container(
          margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.muted.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                textTheme,
                'Subtotal',
                '\$${getSubtotal().toStringAsFixed(2)}',
              ),
              SizedBox(height: 1.5.h),
              _buildSummaryRow(
                textTheme,
                'Delivery Fee',
                '\$${getDeliveryFee().toStringAsFixed(2)}',
              ),
              SizedBox(height: 1.5.h),
              Divider(color: AppColors.muted.withOpacity(0.2)),
              SizedBox(height: 1.5.h),
              _buildSummaryRow(
                textTheme,
                'Total',
                '\$${getTotal().toStringAsFixed(2)}',
                isBold: true,
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOutQuad);
  }

  Widget _buildSummaryRow(
    TextTheme textTheme,
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            fontSize: isBold ? 11.sp : 10.sp,
          ),
        ),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: isBold ? AppColors.primary : null,
            fontSize: isBold ? 11.sp : 10.sp,
          ),
        ),
      ],
    );
  }

  void _showOrderPlacedDialog(BuildContext context, AppLocalizations l10n) {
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20.w,
                height: 20.w,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green[400],
                  size: 10.w,
                ),
              ).animate().scale(
                begin: const Offset(0, 0),
                end: const Offset(1, 1),
                duration: 600.ms,
                curve: Curves.easeOutBack,
              ),
              SizedBox(height: 2.h),
              Text(
                l10n.cartOrderPlaced,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                l10n.cartDeliveredSoon,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              Text(
                'Total: \$${getTotal().toStringAsFixed(2)}',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  widget.onBackPressed?.call();
                },
                child: Text(
                  l10n.cartContinue,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
