import 'package:flutter/material.dart';

import '../data/models/database_helper.dart';
import '../presentation/calendar_screen/calendar_screen.dart';
import '../presentation/dashboard_screen/dashboard_screen.dart';
import '../presentation/task_management_screen/task_management_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String calendarScreen = '/calendar-screen';
  static const String dashboardScreen = '/dashboard-screen';
  static const String taskManagementScreen = '/task-management-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const CalendarScreen(),
    calendarScreen: (context) => const CalendarScreen(),
    dashboardScreen: (context) => const DashboardScreen(),
  };

  /// Handles routes that need arguments (e.g. editing an existing goal).
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == taskManagementScreen) {
      final args =
          settings.arguments is Map ? settings.arguments as Map : null;

      // If a goalId was passed, load the goal and open in edit mode.
      final goalId = args?['goalId'] as String?;
      if (goalId != null) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => _TaskManagementScreenLoader(goalId: goalId),
        );
      }

      // No goalId → open blank form (new goal), optionally pre-fill date.
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const TaskManagementScreen(),
      );
    }
    return null;
  }
}

/// Async loader that fetches the goal from SQLite before pushing the edit screen.
class _TaskManagementScreenLoader extends StatefulWidget {
  final String goalId;
  const _TaskManagementScreenLoader({required this.goalId});

  @override
  State<_TaskManagementScreenLoader> createState() =>
      _TaskManagementScreenLoaderState();
}

class _TaskManagementScreenLoaderState
    extends State<_TaskManagementScreenLoader> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: DatabaseHelper.instance.getGoalById(widget.goalId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return TaskManagementScreen(initialGoal: snapshot.data);
      },
    );
  }
}
