import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../../../theme/app_theme.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/status_badge_widget.dart';
import '../../../routes/app_routes.dart';
import '../../../data/models/goal_model.dart';

class GoalListWidget extends StatefulWidget {
  final List<Goal> goals;
  final Function(String) onDelete;
  final Function(String) onToggleStatus;
  final Function(Goal) onEdit;

  const GoalListWidget({
    super.key,
    required this.goals,
    required this.onDelete,
    required this.onToggleStatus,
    required this.onEdit,
  });

  @override
  State<GoalListWidget> createState() => _GoalListWidgetState();
}

class _GoalListWidgetState extends State<GoalListWidget> {
  String _activeFilter = 'All';

  GoalStatus _statusFromString(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return GoalStatus.completed;
      case 'missed':
        return GoalStatus.missed;
      default:
        return GoalStatus.scheduled;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.goals.where((g) {
      if (_activeFilter == 'All') return true;
      return g.status.toLowerCase() == _activeFilter.toLowerCase();
    }).toList();

    return Column(
      children: [
        // Filter Chips
        Container(
          height: 40,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: ['All', 'Scheduled', 'Completed', 'Missed'].map((filter) {
              final isSelected = _activeFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(filter),
                  selected: isSelected,
                  onSelected: (v) => setState(() => _activeFilter = filter),
                  selectedColor: AppTheme.primary.withAlpha(51),
                  checkmarkColor: AppTheme.primary,
                  labelStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppTheme.primary : AppTheme.onSurfaceMuted,
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // List
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.assignment_outlined,
                  title: 'No goals matching filter',
                  description: 'Try changing the filter or add a new goal.',
                  ctaLabel: 'Go to Calendar',
                  onCta: () =>
                      Navigator.pushNamed(context, AppRoutes.calendarScreen),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final goal = filtered[index];
                    return _GoalListItem(
                      goal: goal,
                      index: index,
                      statusEnum: _statusFromString(goal.status),
                      onDelete: () => widget.onDelete(goal.id),
                      onToggle: () => widget.onToggleStatus(goal.id),
                      onEdit: () => widget.onEdit(goal),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _GoalListItem extends StatefulWidget {
  final Goal goal;
  final int index;
  final GoalStatus statusEnum;
  final VoidCallback onDelete;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  const _GoalListItem({
    required this.goal,
    required this.index,
    required this.statusEnum,
    required this.onDelete,
    required this.onToggle,
    required this.onEdit,
  });

  @override
  State<_GoalListItem> createState() => _GoalListItemState();
}

class _GoalListItemState extends State<_GoalListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    final delay = (widget.index * 50).clamp(0, 300);
    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) _entranceCtrl.forward();
    });
    _slideAnim = Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
        .animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.goal.color);
    final isCompleted = widget.goal.status == 'completed';
    final isMissed = widget.goal.status == 'missed';

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Dismissible(
          key: Key('list_${widget.goal.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppTheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.error,
                  size: 22,
                ),
                const SizedBox(height: 2),
                Text(
                  'Delete',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.error,
                  ),
                ),
              ],
            ),
          ),
          confirmDismiss: (_) async {
            return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  'Delete Goal',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                content: Text(
                  'Remove "${widget.goal.title}" from your schedule?',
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
                    ),
                    child: Text(
                      'Delete',
                      style: GoogleFonts.plusJakartaSans(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
          onDismissed: (_) => widget.onDelete(),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isMissed
                  ? AppTheme.errorContainer
                  : isCompleted
                  ? AppTheme.successContainer
                  : AppTheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border(left: BorderSide(color: color, width: 4)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: InkWell(
              onTap: widget.onToggle,
              borderRadius: BorderRadius.circular(14),
              splashColor: color.withAlpha(20),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color.withAlpha(38),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isCompleted
                                ? Icons.check_rounded
                                : isMissed
                                ? Icons.close_rounded
                                : Icons.flag_rounded,
                            color: color,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.goal.title,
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
                                ),
                              ),
                              StatusBadgeWidget(
                                status: widget.statusEnum,
                                compact: true,
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: widget.onEdit,
                                icon: const Icon(Icons.edit_outlined),
                                iconSize: 18,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                color: AppTheme.primary,
                                tooltip: 'Edit Goal',
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      title: Text(
                                        'Delete Goal',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      content: Text(
                                        'Remove "${widget.goal.title}" from your schedule?',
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
                                          ),
                                          child: Text(
                                            'Delete',
                                            style: GoogleFonts.plusJakartaSans(color: Colors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    widget.onDelete();
                                  }
                                },
                                icon: const Icon(Icons.delete_outline_rounded),
                                iconSize: 18,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                color: AppTheme.error,
                                tooltip: 'Delete Goal',
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.goal.description ?? '',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppTheme.onSurfaceMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: AppTheme.onSurfaceMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.goal.startTime} – ${widget.goal.endTime}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: AppTheme.onSurfaceMuted,
                                  fontFeatures: [
                                    const FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 12,
                                color: AppTheme.onSurfaceMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.goal.date,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: AppTheme.onSurfaceMuted,
                                ),
                              ),
                              const Spacer(),
                              if (widget.goal.hasAlarm)
                                Icon(
                                  Icons.notifications_active_outlined,
                                  size: 13,
                                  color: AppTheme.primary.withAlpha(153),
                                ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withAlpha(26),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  widget.goal.category,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
