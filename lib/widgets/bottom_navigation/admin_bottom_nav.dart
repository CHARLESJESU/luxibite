import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../features/adminside/dashboard/dashboard_screen.dart';
import '../../features/adminside/analytics/analytics_screen.dart';
import '../../features/adminside/orders/orders_screen.dart';

class AdminBottomNavShell extends StatefulWidget {
  const AdminBottomNavShell({Key? key}) : super(key: key);

  @override
  State<AdminBottomNavShell> createState() => _AdminBottomNavShellState();
}

class _AdminBottomNavShellState extends State<AdminBottomNavShell> {
  int _currentIndex = 0;

  late final List<Widget> _pages = [
    const AdminDashboardScreen(),
    const AdminAnalyticsScreen(),
    const AdminOrdersScreen(),
  ];

  void _onTap(int idx) {
    setState(() => _currentIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.cardColor,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.muted,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        currentIndex: _currentIndex,
        onTap: _onTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Orders'),
        ],
      ),
    );
  }
}
