import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../../auth/auth_controller.dart';
import 'dashboard_controller.dart';
import 'dashboard_model.dart';
import 'dashboard_state.dart';
import 'widgets/admin_chat_bot.dart';
import 'chat_controller.dart';
import '../widgets/admin_drawer.dart';
import '../../../core/services/storage_service.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  bool _loadedData = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loadedData) return;
      _loadedData = true;
      ref.read(dashboardControllerProvider.notifier).fetchDashboardData();
    });
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 16}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(radius),
      border: isDark ? null : Border.all(color: AppColors.borderLight, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
          blurRadius: 15,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Logout', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to logout?', style: theme.textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
              context.go('/auth');
            },
            child: Text('Logout', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(dashboardControllerProvider, (previous, next) async {
      if (next.isRestaurantNotFound && !(previous?.isRestaurantNotFound ?? false)) {
        // If restaurant is not found (404), navigate to restaurant select screen
        final storage = ref.read(storageServiceProvider);
        final userCode = await storage.getUserCode() ?? '';
        if (mounted) {
          context.push('/admin-restaurant-select', extra: userCode);
        }
      }
    });

    final dashboardState = ref.watch(dashboardControllerProvider);
    final chatState = ref.watch(chatControllerProvider);

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final theme = Theme.of(context);

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      endDrawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Admin Dashboard',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () => ref.read(dashboardControllerProvider.notifier).fetchDashboardData(),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: AppColors.muted),
            onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildBody(dashboardState),
          const AdminChatBot(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(chatControllerProvider.notifier).toggleVisibility(),
        backgroundColor: AppColors.primary,
        elevation: 8,
        child: Icon(
          chatState.isVisible ? Icons.close : Icons.auto_awesome,
          color: Colors.white,
        ).animate(target: chatState.isVisible ? 1 : 0).rotate(begin: 0, end: 0.25),
      ).animate().scale(delay: 1.seconds, duration: 500.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildBody(DashboardState state) {
    final theme = Theme.of(context);
    if (state.isLoading && state.analytics == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (state.errorMessage != null && state.analytics == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.errorMessage!, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(dashboardControllerProvider.notifier).fetchDashboardData(),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.analytics != null) {
      final analytics = state.analytics!;
      return RefreshIndicator(
        onRefresh: () => ref.read(dashboardControllerProvider.notifier).fetchDashboardData(),
        color: AppColors.primary,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMetricCards(analytics),
              SizedBox(height: 3.h),
              _buildRevenueOverview(analytics),
              SizedBox(height: 3.h),
              _buildRecentOrders(analytics),
              SizedBox(height: 3.h),
              _buildInsightsAndSummary(analytics, state),
              SizedBox(height: 4.h),
            ],
          ).animate().fadeIn(duration: 500.ms),
        ),
      );
    }

    return const SizedBox();
  }

  Widget _buildMetricCards(DashboardAnalytics analytics) {
    final currencyFormatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _MetricCard(
            title: 'Total Revenue',
            value: currencyFormatter.format(analytics.deliveredTotalAmount ?? 0),
            icon: Icons.attach_money,
            color: AppColors.primary,
          ),
          _MetricCard(
            title: 'Total Orders',
            value: (analytics.overallCount ?? 0).toString(),
            icon: Icons.shopping_bag_outlined,
            color: Colors.blueAccent,
          ),
          _MetricCard(
            title: 'Total Users',
            value: (analytics.totalUsers ?? 0).toString(),
            icon: Icons.people_outline,
            color: Colors.greenAccent,
          ),
          _MetricCard(
            title: 'Avg. Order Value',
            value: currencyFormatter.format(analytics.averageDeliveredOrderValue ?? 0),
            icon: Icons.trending_up,
            color: Colors.orangeAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueOverview(DashboardAnalytics analytics) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gridColor = isDark ? AppColors.white.withOpacity(0.08) : AppColors.borderLight;
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Revenue Overview', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              Text('Last 7 Days', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.muted)),
            ],
          ),
          SizedBox(height: 4.h),
          SizedBox(
            height: 25.h,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: gridColor,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (analytics.revenueOverviewChart != null && 
                            index >= 0 && 
                            index < analytics.revenueOverviewChart!.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              analytics.revenueOverviewChart![index].day ?? '',
                              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.muted),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '₹${value.toInt()}',
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.muted),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: analytics.revenueOverviewChart?.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.totalAmount ?? 0);
                    }).toList() ?? [],
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrders(DashboardAnalytics analytics) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.white.withOpacity(0.08) : AppColors.borderLight;
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Orders', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: 2.h),
          if (analytics.recentOrders == null || analytics.recentOrders!.isEmpty)
            Center(child: Text('No recent orders', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted)))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: analytics.recentOrders!.take(5).length,
              separatorBuilder: (context, index) => Divider(color: dividerColor),
              itemBuilder: (context, index) {
                final order = analytics.recentOrders![index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.shopping_bag_outlined, color: AppColors.primary, size: 20),
                  ),
                  title: Text(order.orderCode ?? 'N/A', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                  subtitle: Text('${order.createdDate} • ${order.createdTime}', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.muted)),
                  trailing: Text('₹${order.totalAmount?.toStringAsFixed(0)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                );
              },
            ),
          SizedBox(height: 2.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.push('/admin-orders'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: isDark ? AppColors.white.withOpacity(0.15) : AppColors.borderLight),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('View All Orders', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium?.color)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsAndSummary(DashboardAnalytics analytics, DashboardState state) {
    final theme = Theme.of(context);
    final summary = state.salesInsights?.salesSummary;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          decoration: _cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
                  SizedBox(width: 2.w),
                  Text('AI Sales Insights', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 3.h),
              if (state.isInsightsLoading)
                Column(
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: EdgeInsets.only(bottom: 2.h),
                      child: Container(
                        height: 6.h,
                        decoration: BoxDecoration(
                          color: AppColors.muted.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                )
              else if (state.salesInsights?.insights == null || state.salesInsights!.insights!.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  child: Center(
                    child: Text(
                      'No insights available at the moment.',
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.muted),
                    ),
                  ),
                )
              else
                Column(
                  children: state.salesInsights!.insights!
                      .map(
                        (insight) => Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(bottom: 2.h),
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb_outline, color: AppColors.primary, size: 18),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      insight.title ?? '',
                                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                      insight.insight ?? '',
                                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: _cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.orangeAccent, size: 20),
                  SizedBox(width: 2.w),
                  Text('Quick Summary', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 3.h),
              _SummaryRow(label: 'Top Item', value: summary?.topItem ?? analytics.topSellingItems?.firstOrNull?.foodName ?? 'N/A', isBadge: true),
              _SummaryRow(label: 'Peak Hour', value: summary?.peakHour ?? analytics.peakOrderTimes?.firstOrNull?.hourSlot ?? 'N/A'),
              _SummaryRow(label: 'Best Month', value: summary?.bestMonth ?? analytics.salesPerformanceChart?.firstOrNull?.month ?? 'N/A'),
              _SummaryRow(label: 'Total Revenue', value: '₹${(summary?.totalRevenue ?? analytics.deliveredTotalAmount)?.toStringAsFixed(0) ?? '0'}', isPrimary: true),
              _SummaryRow(label: 'Total Orders', value: '${summary?.totalOrders ?? analytics.deliveredCount ?? 0}'),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: 40.w,
      margin: EdgeInsets.only(right: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? null : Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          SizedBox(height: 2.h),
          Text(title, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.muted)),
          SizedBox(height: 0.5.h),
          FittedBox(
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBadge;
  final bool isPrimary;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBadge = false,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
          if (isBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
            )
          else
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isPrimary ? AppColors.primary : Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
        ],
      ),
    );
  }
}

extension IterableExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
