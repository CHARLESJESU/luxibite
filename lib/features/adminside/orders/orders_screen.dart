import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../widgets/admin_drawer.dart';
import 'orders_controller.dart';
import 'orders_model.dart';
import 'orders_state.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _loadedData = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loadedData) return;
      _loadedData = true;
      ref.read(ordersControllerProvider.notifier).fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ordersControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      endDrawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text(
          'Orders Management',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () =>
                ref.read(ordersControllerProvider.notifier).fetchOrders(),
          ),
          IconButton(
            icon: Icon(Icons.account_circle, color: theme.iconTheme.color?.withOpacity(0.6) ?? AppColors.muted),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      body: _buildBody(context, state),
    );
  }

  Widget _buildBody(BuildContext context, OrdersState state) {
    final theme = Theme.of(context);

    if (state.isLoading && state.orders == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state.errorMessage != null && state.orders == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.red),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  ref.read(ordersControllerProvider.notifier).fetchOrders(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (state.orders != null) {
      if (state.orders!.isEmpty) {
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(ordersControllerProvider.notifier).fetchOrders(),
          color: AppColors.primary,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.muted.withOpacity(0.5)),
                      SizedBox(height: 2.h),
                      Text(
                        'No Orders Yet',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: () =>
            ref.read(ordersControllerProvider.notifier).fetchOrders(),
        color: AppColors.primary,
        child: Column(
          children: [
            _buildTableHeader(context),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.only(bottom: 2.h),
                itemCount: state.orders!.length,
                itemBuilder: (context, index) {
                  final order = state.orders![index];
                  return _buildOrderRow(
                    context,
                    order,
                    state,
                  ).animate().fadeIn(delay: (index * 50).ms);
                },
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox();
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 12}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: isDark ? null : Border.all(color: AppColors.borderLight, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.muted);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('ID', style: headerStyle)),
          Expanded(flex: 3, child: Text('Customer', style: headerStyle)),
          Expanded(flex: 2, child: Text('Amount', style: headerStyle)),
          Expanded(
            flex: 1,
            child: Center(child: Text('View', style: headerStyle)),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderRow(BuildContext context, Order order, OrdersState state) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.orderCode ?? 'N/A',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  order.createdDate ?? '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.userName ?? order.userCode ?? 'N/A',
                  style: theme.textTheme.bodySmall,
                ),
                SizedBox(height: 0.5.h),
                _buildStatusBadge(context, order.orderStatus ?? 'Pending'),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '₹${order.totalAmount?.toStringAsFixed(0) ?? '0'}',
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 1,
            child: SizedBox(
              width: 44,
              height: 44,
              child: IconButton(
                icon: const Icon(
                  Icons.visibility_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                onPressed: () => _showOrderDetails(context, order),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final theme = Theme.of(context);
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showOrderDetails(BuildContext context, Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _OrderDetailsModal(
        order: order,
      ),
    );
  }
}

Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return Colors.green;
    case 'processing':
      return Colors.blue;
    case 'cancelled':
      return Colors.red;
    default:
      return Colors.orange;
  }
}

class _OrderDetailsModal extends StatelessWidget {
  final Order order;

  const _OrderDetailsModal({Key? key, required this.order})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          _buildHandle(isDark),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(6.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  Divider(color: theme.dividerColor, height: 4.h),
                  _buildSectionTitle(context, 'Customer Information'),
                  _buildInfoRow(context, 'Customer Name', order.userName ?? 'N/A'),
                  SizedBox(height: 2.h),
                  _buildSectionTitle(context, 'Delivery Address'),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: _cardDecoration(context, radius: 12),
                    child: Text(
                      order.address?.fullAddress ??
                          'Address details not available',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  _buildSectionTitle(context, 'Order Items'),
                  _buildItemsList(context),
                  Divider(color: theme.dividerColor, height: 4.h),
                  _buildFooter(context),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration(BuildContext context, {double radius = 12}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: isDark ? null : Border.all(color: AppColors.borderLight, width: 1),
    );
  }

  Widget _buildHandle(bool isDark) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 1.5.h),
        width: 10.w,
        height: 5,
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.2) : AppColors.borderLight,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order Detail', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(
              order.orderCode ?? 'N/A',
              style: theme.textTheme.titleMedium?.copyWith(color: AppColors.primary),
            ),
          ],
        ),
        _buildStatusBadgeLarge(context, order.orderStatus ?? 'Pending'),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 1.5.h),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 0.8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(BuildContext context) {
    final theme = Theme.of(context);
    final items = order.items ?? [];
    return Container(
      decoration: _cardDecoration(context, radius: 12),
      child: Column(
        children: [
          _buildItemHeader(context),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Text('No items found', style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted)),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => Divider(color: theme.dividerColor, height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildItemRow(context, item);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildItemHeader(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final style = theme.textTheme.bodySmall?.copyWith(fontSize: 10, fontWeight: FontWeight.bold);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : AppColors.borderLight.withOpacity(0.5),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('Food Name', style: style)),
          Expanded(flex: 1, child: Center(child: Text('Qty', style: style))),
          Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: Text('Price', style: style))),
        ],
      ),
    );
  }

  Widget _buildItemRow(BuildContext context, OrderItem item) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(item.foodName ?? 'N/A', style: theme.textTheme.bodySmall),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Text(
                item.quantity?.toString() ?? '0',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '₹${item.price?.toStringAsFixed(0) ?? '0'}',
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total Amount',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            '₹${order.totalAmount?.toStringAsFixed(0) ?? '0'}',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadgeLarge(BuildContext context, String status) {
    final theme = Theme.of(context);
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        status.toUpperCase(),
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
