import '../../../core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import 'order_history_controller.dart';
import 'Order%20Detail/order_detail_screen.dart';

class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderHistoryControllerProvider.notifier).loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final state = ref.watch(orderHistoryControllerProvider);
    final controller = ref.read(orderHistoryControllerProvider.notifier);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.orderHistoryTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter status chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Row(
              children:
                  [
                        AppLocalizations.of(context)!.orderFilterAll,
                        AppLocalizations.of(context)!.orderFilterDelivered,
                        AppLocalizations.of(context)!.orderFilterPending,
                        AppLocalizations.of(context)!.orderFilterProcessing,
                        AppLocalizations.of(context)!.orderFilterCancelled,
                      ]
                      .map(
                        (status) => Padding(
                          padding: EdgeInsets.only(right: 2.w),
                          child: FilterChip(
                            label: Text(status),
                            selected: state.filterStatus == status,
                            onSelected: (selected) {
                              if (selected) controller.setFilterStatus(status);
                            },
                            showCheckmark: false,
                            selectedColor: AppColors.primary,
                            backgroundColor: theme.cardColor,
                            side: BorderSide(
                              color: state.filterStatus == status
                                  ? AppColors.primary
                                  : AppColors.muted.withOpacity(0.3),
                            ),
                            labelStyle: textTheme.bodySmall?.copyWith(
                              color: state.filterStatus == status
                                  ? AppColors.white
                                  : AppColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
          // Orders list
          Expanded(
            child: state.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  )
                : state.errorMessage != null
                ? _buildErrorState(context, textTheme, state.errorMessage!, controller)
                : state.filteredOrders.isEmpty
                ? _buildEmptyState(context, textTheme)
                : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                    itemCount: state.filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = state.filteredOrders[index];
                      return _buildOrderCard(context, order, textTheme, theme);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    TextTheme textTheme,
    String message,
    OrderHistoryController controller,
  ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 16.w, color: Colors.red[400]),
            SizedBox(height: 2.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            SizedBox(height: 2.h),
            ElevatedButton(
              onPressed: () => controller.loadOrders(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.menuRetry,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, TextTheme textTheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 20.w, color: AppColors.muted),
          SizedBox(height: 2.h),
          Text(
            AppLocalizations.of(context)!.orderNoOrdersYet,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 1.h),
          Text(
            AppLocalizations.of(context)!.orderHistoryEmptyDesc,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    dynamic order,
    TextTheme textTheme,
    ThemeData theme,
  ) {
    final statusColor = _getStatusColor(order.orderStatus);
    final dateFormat = DateFormat('dd MMM, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Order code, status, amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderCode,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    dateFormat.format(DateTime.parse(order.createdDate)),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.5.w,
                      vertical: 0.8.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.orderStatus,
                      style: textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Items count and Total amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppLocalizations.of(context)!.orderItemsLabel} (${order.items.length})',
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '₹${order.totalAmount.toStringAsFixed(0)}',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),

          // Timeline and View Details button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTimelineItem(
                        textTheme,
                        AppLocalizations.of(context)!.orderStatusOrdered,
                        timeFormat.format(
                          DateTime.parse(
                            '${order.createdDate} ${order.createdTime}',
                          ),
                        ),
                      ),
                    ),
                    if (order.orderStatus ==
                            AppLocalizations.of(
                              context,
                            )!.orderFilterDelivered &&
                        order.deliveredDate != null &&
                        order.deliveredTime != null)
                      Expanded(
                        child: _buildTimelineItem(
                          textTheme,
                          AppLocalizations.of(context)!.orderFilterDelivered,
                          timeFormat.format(
                            DateTime.parse(
                              '${order.deliveredDate} ${order.deliveredTime}',
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(order: order),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.orderViewDetails,
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(TextTheme textTheme, String label, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.muted,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 0.3.h),
        Text(
          time,
          style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.muted;
    }
  }
}
