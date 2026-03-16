import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'package:flutter_animate/flutter_animate.dart';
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

  double getTax() {
    return getSubtotal() * 0.08;
  }

  double getTotal() {
    return getSubtotal() + getDeliveryFee() + getTax();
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
          'Order Summary',
          style: textTheme.titleLarge?.copyWith(
            fontSize: 15.5.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_cartItems.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red[400]),
              onPressed: () {
                setState(() {
                  _cartItems.clear();
                });
              },
            ),
        ],
      ),
      body: _cartItems.isEmpty
          ? _buildEmptyCart(context, l10n)
          : Column(
              children: [
                // ── Cart Items List ─────────────────────────────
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

                // ── Order Summary ───────────────────────────────
                _buildOrderSummary(context, textTheme),

                // ── Place Order Button ───────────────────────────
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
                          onPressed: () {
                            _showOrderPlacedDialog(context, l10n);
                          },
                          child: Text(
                            'Place Order',
                            style: textTheme.bodyLarge?.copyWith(
                              color: AppColors.white,
                              fontSize: 13.5.sp,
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

  // ── Empty Cart View ─────────────────────────────────────────────────────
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
            'Your cart is empty',
            style: textTheme.titleLarge?.copyWith(
              fontSize: 15.5.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Add some items to get started',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.muted,
              fontSize: 13.sp,
            ),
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
                'Continue Shopping',
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.white,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Cart Item ───────────────────────────────────────────────────────────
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
              // ── Item Image ──────────────────────────────────────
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

              // ── Item Details ────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '\$${item.price.toStringAsFixed(2)}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Quantity Controls ───────────────────────────────
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.w),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        _updateItemQuantity(item, item.quantity - 1);
                      },
                      child: Icon(
                        Icons.remove,
                        color: AppColors.primary,
                        size: 5.w,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      '${item.quantity}',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 13.sp,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    GestureDetector(
                      onTap: () {
                        _updateItemQuantity(item, item.quantity + 1);
                      },
                      child: Icon(
                        Icons.add,
                        color: AppColors.primary,
                        size: 5.w,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeOutQuad)
        .slideX(begin: -0.1, end: 0, curve: Curves.easeOutQuad);
  }

  // ── Order Summary Section ───────────────────────────────────────────────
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
              _buildSummaryRow(
                textTheme,
                'Tax (8%)',
                '\$${getTax().toStringAsFixed(2)}',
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
            fontSize: isBold ? 13.5.sp : 12.5.sp,
          ),
        ),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: isBold ? AppColors.primary : null,
            fontSize: isBold ? 13.5.sp : 12.5.sp,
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
                'Order Placed!',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Your order will be delivered soon',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                  fontSize: 13.sp,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              Text(
                'Total: \$${getTotal().toStringAsFixed(2)}',
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 14.sp,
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
                  'Continue',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.white,
                    fontSize: 13.5.sp,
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
