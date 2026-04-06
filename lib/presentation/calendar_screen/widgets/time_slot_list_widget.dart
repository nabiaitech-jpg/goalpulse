import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/database_helper.dart';
import '../../../data/models/goal_model.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_theme.dart';

class TimeSlotListWidget extends StatefulWidget {
  final List<Goal> goals;
  final VoidCallback onGoalChanged;

  const TimeSlotListWidget({
    super.key,
    required this.goals,
    required this.onGoalChanged,
  });

  @override
  State<TimeSlotListWidget> createState() => _TimeSlotListWidgetState();
}

class _TimeSlotListWidgetState extends State<TimeSlotListWidget> {
  @override
  Widget build(BuildContext context) {
    if (widget.goals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_available_rounded,
                size: 48,
                color: AppTheme.onSurfaceMuted.withAlpha(100),
              ),
              const SizedBox(height: 12),
              Text(
                'No goals for this day',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppTheme.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap + to schedule a goal',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppTheme.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: widget.goals.asMap().entries.map((entry) {
        final goal = entry.value;
        return _TimeSlotItem(
          key: ValueKey(goal.id),
          goal: goal,
          onDelete: () async {
            await DatabaseHelper.instance.deleteGoal(goal.id);
            widget.onGoalChanged();
          },
          onEdit: () => _openEdit(context, goal),
          onToggleComplete: () => _toggleComplete(goal),
        );
      }).toList(),
    );
  }

  void _openEdit(BuildContext context, Goal goal) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.taskManagementScreen,
      arguments: {'goalId': goal.id},
    );
    widget.onGoalChanged();
  }

  Future<void> _toggleComplete(Goal goal) async {
    final newStatus = goal.status == 'completed' ? 'scheduled' : 'completed';
    final updated = Goal(
      id: goal.id,
      title: goal.title,
      description: goal.description,
      date: goal.date,
      startTime: goal.startTime,
      endTime: goal.endTime,
      status: newStatus,
      color: goal.color,
      category: goal.category,
      hasAlarm: goal.hasAlarm,
      priority: goal.priority,
      tags: goal.tags,
    );
    await DatabaseHelper.instance.updateGoal(updated);
    widget.onGoalChanged();
  }
}

// ─── Individual time slot item ─────────────────────────────────────────────────

class _TimeSlotItem extends StatelessWidget {
  final Goal goal;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onToggleComplete;

  const _TimeSlotItem({
    super.key,
    required this.goal,
    required this.onDelete,
    required this.onEdit,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = goal.status == 'completed';
    final goalColor = Color(goal.color);

    return Dismissible(
      key: ValueKey('dismiss_${goal.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        final result = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'Delete Goal?',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
            content: Text(
              'Are you sure you want to delete "${goal.title}"? This cannot be undone.',
              style: GoogleFonts.plusJakartaSans(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppTheme.onSurfaceMuted,
                  ),
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Delete',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
        return result == true;
      },
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.error.withAlpha(200),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.white, size: 24),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: goalColor.withAlpha(60),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left color accent bar
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: goalColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              goal.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isCompleted
                                    ? AppTheme.onSurfaceMuted
                                    : AppTheme.onSurface,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Edit button
                          IconButton(
                            onPressed: onEdit,
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                            ),
                            color: AppTheme.primary,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            tooltip: 'Edit goal',
                          ),
                          // Complete toggle
                          GestureDetector(
                            onTap: onToggleComplete,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCompleted
                                    ? AppTheme.success
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isCompleted
                                      ? AppTheme.success
                                      : AppTheme.outline,
                                  width: 2,
                                ),
                              ),
                              child: isCompleted
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: AppTheme.onSurfaceMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${goal.startTime} – ${goal.endTime}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: AppTheme.onSurfaceMuted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: _CategoryChip(
                              label: goal.category,
                              color: goalColor,
                            ),
                          ),
                          if (goal.hasAlarm) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.notifications_active_rounded,
                              size: 12,
                              color: AppTheme.warning,
                            ),
                          ],
                        ],
                      ),
                      if (goal.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          goal.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppTheme.onSurfaceMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color color;

  const _CategoryChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
