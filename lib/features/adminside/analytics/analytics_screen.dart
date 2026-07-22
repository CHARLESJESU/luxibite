import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../dashboard/dashboard_model.dart';
import 'analytics_controller.dart';
import 'analytics_state.dart';
import '../widgets/admin_drawer.dart';

class AdminAnalyticsScreen extends ConsumerStatefulWidget {
  const AdminAnalyticsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends ConsumerState<AdminAnalyticsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _loadedData = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loadedData) return;
      _loadedData = true;
      ref.read(analyticsControllerProvider.notifier).fetchAnalyticsData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final analyticsState = ref.watch(analyticsControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      endDrawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        title: Text(
          'Restaurant Analytics',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () => ref.read(analyticsControllerProvider.notifier).fetchAnalyticsData(),
          ),
          IconButton(
            icon: Icon(Icons.account_circle, color: theme.iconTheme.color?.withOpacity(0.6) ?? AppColors.muted),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      body: _buildBody(context, analyticsState),
    );
  }

  Widget _buildBody(BuildContext context, AnalyticsState state) {
    final theme = Theme.of(context);

    if (state.isLoading && state.analytics == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (state.errorMessage != null && state.analytics == null) {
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
              onPressed: () => ref.read(analyticsControllerProvider.notifier).fetchAnalyticsData(),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (state.analytics != null) {
      final analytics = state.analytics!;
      return RefreshIndicator(
        onRefresh: () => ref.read(analyticsControllerProvider.notifier).fetchAnalyticsData(),
        color: AppColors.primary,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSalesPerformance(context, analytics),
              SizedBox(height: 3.h),
              _buildCategoryDistribution(context, analytics),
              SizedBox(height: 3.h),
              _buildTopSellingItems(context, analytics),
              SizedBox(height: 3.h),
              _buildPeakOrderTimes(context, analytics),
              SizedBox(height: 4.h),
            ],
          ).animate().fadeIn(duration: 500.ms),
        ),
      );
    }

    return const SizedBox();
  }

  // ── Helper: Card decoration (bordered in light, shadow-only in dark) ────
  BoxDecoration _cardDecoration(BuildContext context, {double radius = 20}) {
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

  Widget _buildSalesPerformance(BuildContext context, DashboardAnalytics analytics) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gridColor = isDark ? Colors.white.withOpacity(0.06) : AppColors.borderLight;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: AppColors.muted);
    final chartData = analytics.salesPerformanceChart ?? [];
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sales Performance',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4.h),
          SizedBox(
            height: 30.h,
            child: chartData.isEmpty
                ? Center(
                    child: Text(
                      'No sales data available',
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                  )
                : LineChart(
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
                        if (index >= 0 && index < chartData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10.0),
                            child: Text(chartData[index].month ?? '', style: labelStyle),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) {
                        return Text('₹${value.toInt()}', style: labelStyle);
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.totalAmount ?? 0);
                    }).toList(),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 5,
                        color: AppColors.primary,
                        strokeWidth: 2,
                        strokeColor: theme.cardColor,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.2),
                          AppColors.primary.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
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

  Widget _buildCategoryDistribution(BuildContext context, DashboardAnalytics analytics) {
    final theme = Theme.of(context);
    final categories = analytics.categoryDistribution ?? [];
    final colors = [
      AppColors.primary,
      Colors.orangeAccent,
      Colors.deepOrangeAccent,
      Colors.brown,
      Colors.orange,
      Colors.deepOrange,
      Colors.amber,
    ];

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category Distribution',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2.h),
          SizedBox(
            height: 35.h,
            child: categories.isEmpty
                ? Center(
                    child: Text(
                      'No category data available',
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                  )
                : Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: 60,
                    sections: categories.asMap().entries.map((e) {
                      final index = e.key;
                      final category = e.value;
                      return PieChartSectionData(
                        color: colors[index % colors.length],
                        value: (category.quantity ?? 0).toDouble(),
                        title: '',
                        radius: 40,
                        badgeWidget: _Badge(
                          context,
                          '${category.foodCategory}\n${category.quantity}',
                          size: 40,
                          borderColor: colors[index % colors.length],
                        ),
                        badgePositionPercentageOffset: 1.3,
                      );
                    }).toList(),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${analytics.totalSales ?? 0}',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'TOTAL SALES',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        color: AppColors.muted,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSellingItems(BuildContext context, DashboardAnalytics analytics) {
    final theme = Theme.of(context);
    final items = analytics.topSellingItems ?? [];
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Selling Items',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 3.h),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Text(
                'No items sold yet',
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final item = items[index];
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.foodName ?? 'N/A',
                            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${item.totalOrders} orders',
                            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '#${index + 1}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPeakOrderTimes(BuildContext context, DashboardAnalytics analytics) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: AppColors.muted);
    final peakTimes = analytics.peakOrderTimes ?? [];
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Peak Order Times',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4.h),
          SizedBox(
            height: 30.h,
            child: peakTimes.isEmpty
                ? Center(
                    child: Text(
                      'No order-time data available',
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                  )
                : BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        return Text(value.toInt().toString(), style: labelStyle);
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < peakTimes.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10.0),
                            child: Text(
                              peakTimes[index].hourSlot ?? '',
                              style: labelStyle?.copyWith(fontSize: 10),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: peakTimes.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: (e.value.orderCount ?? 0).toDouble(),
                        color: AppColors.primary,
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: (peakTimes.map((p) => p.orderCount ?? 0).fold<int>(0, (a, b) => a > b ? a : b)).toDouble(),
                          color: isDark ? Colors.white.withOpacity(0.04) : AppColors.borderLight,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final BuildContext parentContext;
  final String text;
  final double size;
  final Color borderColor;

  const _Badge(this.parentContext, this.text, {required this.size, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(parentContext);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor.withOpacity(0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.2 : 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 10,
          color: theme.textTheme.bodyLarge?.color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
