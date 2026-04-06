import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';

class AppNavigation extends StatelessWidget {
  final int currentIndex;

  const AppNavigation({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    if (isTablet) {
      return NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => _navigateTo(context, index),
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.primaryContainer,
        selectedIconTheme: const IconThemeData(
          color: AppTheme.primary,
          size: 24,
        ),
        unselectedIconTheme: const IconThemeData(
          color: AppTheme.onSurfaceMuted,
          size: 24,
        ),
        labelType: NavigationRailLabelType.all,
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded),
            label: Text('Calendar'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: Text('Dashboard'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt_rounded),
            label: Text('Goals'),
          ),
        ],
      );
    }

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => _navigateTo(context, index),
      backgroundColor: AppTheme.surface,
      indicatorColor: AppTheme.primaryContainer,
      height: 72,
      animationDuration: const Duration(milliseconds: 250),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.calendar_today_outlined),
          selectedIcon: Icon(Icons.calendar_today_rounded),
          label: 'Calendar',
        ),
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard_rounded),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.task_alt_outlined),
          selectedIcon: Icon(Icons.task_alt_rounded),
          label: 'Goals',
        ),
      ],
    );
  }

  void _navigateTo(BuildContext context, int index) {
    final routes = [
      AppRoutes.calendarScreen,
      AppRoutes.dashboardScreen,
      AppRoutes.taskManagementScreen,
    ];
    if (index != currentIndex) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        routes[index],
        (route) => false,
      );
    }
  }
}
