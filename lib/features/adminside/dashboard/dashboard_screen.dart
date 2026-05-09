import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/styles/text_styles.dart';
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

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Logout', style: AppTextStyles.title),
        content: Text('Are you sure you want to logout?', style: AppTextStyles.normal),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.label.copyWith(color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
              context.go('/auth');
            },
            child: Text('Logout', style: AppTextStyles.label.copyWith(color: Colors.red)),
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

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.background,
      endDrawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Admin Dashboard', style: AppTextStyles.title),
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
    if (state.isLoading && state.analytics == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (state.errorMessage != null && state.analytics == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.errorMessage!, style: AppTextStyles.normal.copyWith(color: Colors.red)),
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
              _buildInsightsAndSummary(analytics),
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
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Revenue Overview', style: AppTextStyles.subtitle.copyWith(fontWeight: FontWeight.bold)),
              Text('Last 7 Days', style: AppTextStyles.label.copyWith(color: AppColors.muted)),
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
                    color: AppColors.white.withOpacity(0.05),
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
                              style: AppTextStyles.label.copyWith(fontSize: 10, color: AppColors.muted),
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
                          style: AppTextStyles.label.copyWith(fontSize: 10, color: AppColors.muted),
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
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Orders', style: AppTextStyles.subtitle.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: 2.h),
          if (analytics.recentOrders == null || analytics.recentOrders!.isEmpty)
            Center(child: Text('No recent orders', style: AppTextStyles.normal.copyWith(color: AppColors.muted)))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: analytics.recentOrders!.take(5).length,
              separatorBuilder: (context, index) => Divider(color: AppColors.white.withOpacity(0.05)),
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
                  title: Text(order.orderCode ?? 'N/A', style: AppTextStyles.normal.copyWith(fontWeight: FontWeight.bold)),
                  subtitle: Text('${order.createdDate} • ${order.createdTime}', style: AppTextStyles.label.copyWith(fontSize: 10, color: AppColors.muted)),
                  trailing: Text('₹${order.totalAmount?.toStringAsFixed(0)}', style: AppTextStyles.normal.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                );
              },
            ),
          SizedBox(height: 2.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.white.withOpacity(0.1)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('View All Orders', style: AppTextStyles.label),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsAndSummary(DashboardAnalytics analytics) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
                  SizedBox(width: 2.w),
                  Text('AI Sales Insights', style: AppTextStyles.subtitle.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 4.h),
              Center(
                child: Text(
                  'No insights available at the moment.',
                  style: AppTextStyles.label.copyWith(color: AppColors.muted),
                ),
              ),
              SizedBox(height: 4.h),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.orangeAccent, size: 20),
                  SizedBox(width: 2.w),
                  Text('Quick Summary', style: AppTextStyles.subtitle.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 3.h),
              _SummaryRow(label: 'Top Item', value: analytics.topSellingItems?.firstOrNull?.foodName ?? 'N/A', isBadge: true),
              _SummaryRow(label: 'Peak Hour', value: analytics.peakOrderTimes?.firstOrNull?.hourSlot ?? 'N/A'),
              _SummaryRow(label: 'Best Month', value: analytics.salesPerformanceChart?.firstOrNull?.month ?? 'N/A'),
              _SummaryRow(label: 'Total Revenue', value: '₹${analytics.deliveredTotalAmount?.toStringAsFixed(0)}', isPrimary: true),
              _SummaryRow(label: 'Total Orders', value: '${analytics.deliveredCount ?? 0}'),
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
    return Container(
      width: 40.w,
      margin: EdgeInsets.only(right: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white.withOpacity(0.05)),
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
          Text(title, style: AppTextStyles.label.copyWith(color: AppColors.muted, fontSize: 11)),
          SizedBox(height: 0.5.h),
          FittedBox(
            child: Text(
              value,
              style: AppTextStyles.title.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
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
          Text(label, style: AppTextStyles.normal.copyWith(color: AppColors.muted)),
          if (isBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Text(value, style: AppTextStyles.label.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
            )
          else
            Text(
              value,
              style: AppTextStyles.normal.copyWith(
                fontWeight: FontWeight.bold,
                color: isPrimary ? AppColors.primary : AppColors.white,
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
