import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_loader.dart';
import '../home/home_controller.dart';

class OrderSummaryScreen extends ConsumerStatefulWidget {
  const OrderSummaryScreen({super.key});

  @override
  ConsumerState<OrderSummaryScreen> createState() =>
      _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends ConsumerState<OrderSummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(homeControllerProvider.notifier).loadOrderAnalysis();
    });
  }

  Widget _statCard(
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(homeControllerProvider);
    final orderSummary = state.orderAnalysisData?.orderSummary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.homeOrderSummary,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: state.isLoading && orderSummary == null
          ? const AppLoader()
          : orderSummary == null
              ? Center(
                  child: Text(
                    state.errorMessage ?? l10n.orderHistoryEmptyDesc,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.muted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.all(5.w),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              context,
                              l10n.homeTotalOrders,
                              '${orderSummary.totalOrders}',
                              Icons.shopping_bag,
                              Colors.blue,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: _statCard(
                              context,
                              l10n.homeTotalSpent,
                              '₹${orderSummary.totalSpent}',
                              Icons.attach_money,
                              Colors.green,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              context,
                              l10n.homeDelivered,
                              '${orderSummary.deliveredCount}',
                              Icons.done_all,
                              Colors.teal,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: _statCard(
                              context,
                              l10n.homeProcessing,
                              '${orderSummary.processingCount}',
                              Icons.hourglass_bottom,
                              Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              context,
                              l10n.homeCancelled,
                              '${orderSummary.cancelledCount}',
                              Icons.close,
                              Colors.red,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          const Expanded(child: SizedBox.shrink()),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}
