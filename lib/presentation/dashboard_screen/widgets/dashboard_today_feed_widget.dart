import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../../../widgets/status_badge_widget.dart';
import '../../../data/models/database_helper.dart';
import '../../../data/models/goal_model.dart';
import '../../../services/notification_service.dart';

class DashboardTodayFeedWidget extends StatefulWidget {
  final List<Goal> goals;

  const DashboardTodayFeedWidget({super.key, required this.goals});

  @override
  State<DashboardTodayFeedWidget> createState() => _DashboardTodayFeedWidgetState();
}

class _DashboardTodayFeedWidgetState extends State<DashboardTodayFeedWidget> {
  GoalStatus _statusFromEnum(String s) {
    switch (s) {
      case 'completed':
        return GoalStatus.completed;
      case 'in_progress':
        return GoalStatus.inProgress;
      case 'missed':
        return GoalStatus.missed;
      case 'skipped':
        return GoalStatus.skipped;
      default:
        return GoalStatus.scheduled;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.today_rounded,
                  size: 18,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Today\'s Goals',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_active_outlined, color: AppTheme.primary),
                  tooltip: 'Test Notification (5s)',
                  onPressed: () async {
                    final ns = NotificationService();
                    await ns.scheduleGoalAlarm(
                      id: 9999,
                      title: 'Test Notification Works!',
                      body: 'If you see this, notifications are working properly.',
                      scheduledTime: DateTime.now().add(const Duration(seconds: 5)),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Test notification scheduled in 5 seconds')),
                    );
                  },
                ),
                const Spacer(),
                Text(
                  '${widget.goals.where((g) => g.status == 'completed').length}/${widget.goals.length}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    fontFeatures: [const FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          ...widget.goals.isEmpty
              ? [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 40,
                            color: AppTheme.onSurfaceMuted.withAlpha(50),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No goals for today',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: AppTheme.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ]
              : widget.goals.map(
                  (goal) => _GoalFeedItem(
                    goal: goal,
                    statusEnum: _statusFromEnum(goal.status),
                  ),
                ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _GoalFeedItem extends StatelessWidget {
  final Goal goal;
  final GoalStatus statusEnum;

  const _GoalFeedItem({required this.goal, required this.statusEnum});

  @override
  Widget build(BuildContext context) {
    final color = Color(goal.color);
    final isCompleted = goal.status == 'completed';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withAlpha(38),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check_rounded : Icons.schedule_rounded,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isCompleted
                        ? AppTheme.onSurfaceMuted
                        : AppTheme.onSurface,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${goal.startTime} – ${goal.endTime}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppTheme.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadgeWidget(status: statusEnum, compact: true),
        ],
      ),
    );
  }
}

