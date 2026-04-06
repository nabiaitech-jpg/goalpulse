import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

enum GoalStatus { scheduled, inProgress, completed, missed, skipped }

class StatusBadgeWidget extends StatelessWidget {
  final GoalStatus status;
  final bool compact;

  const StatusBadgeWidget({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: config['bg'] as Color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: (config['color'] as Color).withAlpha(77)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: config['color'] as Color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            config['label'] as String,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: config['color'] as Color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getConfig() {
    switch (status) {
      case GoalStatus.scheduled:
        return {
          'label': 'Scheduled',
          'color': AppTheme.primary,
          'bg': AppTheme.primaryContainer,
        };
      case GoalStatus.inProgress:
        return {
          'label': 'In Progress',
          'color': AppTheme.warning,
          'bg': AppTheme.warningContainer,
        };
      case GoalStatus.completed:
        return {
          'label': 'Completed',
          'color': AppTheme.success,
          'bg': AppTheme.successContainer,
        };
      case GoalStatus.missed:
        return {
          'label': 'Missed',
          'color': AppTheme.error,
          'bg': AppTheme.errorContainer,
        };
      case GoalStatus.skipped:
        return {
          'label': 'Skipped',
          'color': AppTheme.onSurfaceMuted,
          'bg': AppTheme.surfaceVariant,
        };
    }
  }
}
