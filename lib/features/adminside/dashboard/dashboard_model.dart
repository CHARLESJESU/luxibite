import 'dart:convert';

class DashboardAnalytics {
  final String? restaurantCode;
  final int? totalUsers;
  final double? deliveredTotalAmount;
  final int? deliveredCount;
  final int? processingCount;
  final int? cancelledCount;
  final int? overallCount;
  final double? averageDeliveredOrderValue;
  final List<RevenueOverviewChart>? revenueOverviewChart;
  final List<RecentOrder>? recentOrders;
  final List<SalesPerformanceChart>? salesPerformanceChart;
  final List<CategoryDistribution>? categoryDistribution;
  final int? totalSales;
  final List<TopSellingItem>? topSellingItems;
  final List<PeakOrderTime>? peakOrderTimes;

  DashboardAnalytics({
    this.restaurantCode,
    this.totalUsers,
    this.deliveredTotalAmount,
    this.deliveredCount,
    this.processingCount,
    this.cancelledCount,
    this.overallCount,
    this.averageDeliveredOrderValue,
    this.revenueOverviewChart,
    this.recentOrders,
    this.salesPerformanceChart,
    this.categoryDistribution,
    this.totalSales,
    this.topSellingItems,
    this.peakOrderTimes,
  });

  factory DashboardAnalytics.fromJson(Map<String, dynamic> json) {
    return DashboardAnalytics(
      restaurantCode: json['restaurantCode'],
      totalUsers: json['totalUsers'],
      deliveredTotalAmount: (json['deliveredTotalAmount'] as num?)?.toDouble(),
      deliveredCount: json['deliveredCount'],
      processingCount: json['processingCount'],
      cancelledCount: json['cancelledCount'],
      overallCount: json['overallCount'],
      averageDeliveredOrderValue: (json['averageDeliveredOrderValue'] as num?)?.toDouble(),
      revenueOverviewChart: json['revenueOverviewChart'] != null
          ? List<RevenueOverviewChart>.from(
              json['revenueOverviewChart'].map((x) => RevenueOverviewChart.fromJson(x)))
          : null,
      recentOrders: json['recentOrders'] != null
          ? List<RecentOrder>.from(json['recentOrders'].map((x) => RecentOrder.fromJson(x)))
          : null,
      salesPerformanceChart: json['salesPerformanceChart'] != null
          ? List<SalesPerformanceChart>.from(
              json['salesPerformanceChart'].map((x) => SalesPerformanceChart.fromJson(x)))
          : null,
      categoryDistribution: json['categoryDistribution'] != null
          ? List<CategoryDistribution>.from(
              json['categoryDistribution'].map((x) => CategoryDistribution.fromJson(x)))
          : null,
      totalSales: json['totalSales'],
      topSellingItems: json['topSellingItems'] != null
          ? List<TopSellingItem>.from(json['topSellingItems'].map((x) => TopSellingItem.fromJson(x)))
          : null,
      peakOrderTimes: json['peakOrderTimes'] != null
          ? List<PeakOrderTime>.from(json['peakOrderTimes'].map((x) => PeakOrderTime.fromJson(x)))
          : null,
    );
  }
}

class SalesInsight {
  final String? title;
  final String? insight;

  SalesInsight({this.title, this.insight});

  factory SalesInsight.fromJson(Map<String, dynamic> json) {
    return SalesInsight(title: json['title'], insight: json['insight']);
  }
}

class SalesInsightsSummary {
  final String? topItem;
  final String? peakHour;
  final String? bestMonth;
  final double? totalRevenue;
  final int? totalOrders;

  SalesInsightsSummary({
    this.topItem,
    this.peakHour,
    this.bestMonth,
    this.totalRevenue,
    this.totalOrders,
  });

  factory SalesInsightsSummary.fromJson(Map<String, dynamic> json) {
    return SalesInsightsSummary(
      topItem: json['topItem'],
      peakHour: json['peakHour'],
      bestMonth: json['bestMonth'],
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble(),
      totalOrders: json['totalOrders'],
    );
  }
}

class SalesInsightsData {
  final String? generatedAt;
  final List<SalesInsight>? insights;
  final SalesInsightsSummary? salesSummary;

  SalesInsightsData({this.generatedAt, this.insights, this.salesSummary});

  factory SalesInsightsData.fromJson(Map<String, dynamic> json) {
    return SalesInsightsData(
      generatedAt: json['generatedAt'],
      insights: json['insights'] != null
          ? List<SalesInsight>.from(json['insights'].map((x) => SalesInsight.fromJson(x)))
          : null,
      salesSummary: json['salesSummary'] != null
          ? SalesInsightsSummary.fromJson(json['salesSummary'])
          : null,
    );
  }
}

class RevenueOverviewChart {
  final String? day;
  final String? date;
  final double? totalAmount;

  RevenueOverviewChart({this.day, this.date, this.totalAmount});

  factory RevenueOverviewChart.fromJson(Map<String, dynamic> json) {
    return RevenueOverviewChart(
      day: json['day'],
      date: json['date'],
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
    );
  }
}

class RecentOrder {
  final String? orderCode;
  final double? totalAmount;
  final String? createdDate;
  final String? createdTime;

  RecentOrder({this.orderCode, this.totalAmount, this.createdDate, this.createdTime});

  factory RecentOrder.fromJson(Map<String, dynamic> json) {
    return RecentOrder(
      orderCode: json['orderCode'],
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      createdDate: json['createdDate'],
      createdTime: json['createdTime'],
    );
  }
}

class SalesPerformanceChart {
  final String? month;
  final int? year;
  final double? totalAmount;

  SalesPerformanceChart({this.month, this.year, this.totalAmount});

  factory SalesPerformanceChart.fromJson(Map<String, dynamic> json) {
    return SalesPerformanceChart(
      month: json['month'],
      year: json['year'],
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
    );
  }
}

class CategoryDistribution {
  final String? foodCategory;
  final int? quantity;

  CategoryDistribution({this.foodCategory, this.quantity});

  factory CategoryDistribution.fromJson(Map<String, dynamic> json) {
    return CategoryDistribution(
      foodCategory: json['foodCategory'],
      quantity: json['quantity'],
    );
  }
}

class TopSellingItem {
  final String? foodCode;
  final String? foodName;
  final int? totalOrders;

  TopSellingItem({this.foodCode, this.foodName, this.totalOrders});

  factory TopSellingItem.fromJson(Map<String, dynamic> json) {
    return TopSellingItem(
      foodCode: json['foodCode'],
      foodName: json['foodName'],
      totalOrders: json['totalOrders'],
    );
  }
}

class PeakOrderTime {
  final int? hour;
  final String? hourSlot;
  final int? orderCount;

  PeakOrderTime({this.hour, this.hourSlot, this.orderCount});

  factory PeakOrderTime.fromJson(Map<String, dynamic> json) {
    return PeakOrderTime(
      hour: json['hour'],
      hourSlot: json['hourSlot'],
      orderCount: json['orderCount'],
    );
  }
}
