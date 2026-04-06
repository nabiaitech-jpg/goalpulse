import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class DashboardKpiRowWidget extends StatelessWidget {
  final int streak;
  final int monthCompleted;
  final int monthTotal;
  final int todayCompleted;
  final int todayTotal;

  const DashboardKpiRowWidget({
    super.key,
    required this.streak,
    required this.monthCompleted,
    required this.monthTotal,
    required this.todayCompleted,
    required this.todayTotal,
  });

  @override
  Widget build(BuildContext context) {
    final monthPct = monthTotal == 0
        ? 0
        : ((monthCompleted / monthTotal) * 100).round();
    final remaining = todayTotal - todayCompleted;

    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppTheme.secondary,
            iconBg: AppTheme.secondaryContainer,
            label: 'Day Streak',
            value: '$streak',
            unit: 'days',
            trend: '+2 this week',
            trendPositive: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _KpiCard(
            icon: Icons.calendar_month_rounded,
            iconColor: AppTheme.tertiary,
            iconBg: AppTheme.tertiaryContainer,
            label: 'This Month',
            value: '$monthPct%',
            unit: '$monthCompleted/$monthTotal goals',
            trend: monthPct >= 75 ? 'On track 🎯' : 'Needs focus',
            trendPositive: monthPct >= 75,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _KpiCard(
            icon: Icons.pending_actions_rounded,
            iconColor: remaining > 3 ? AppTheme.warning : AppTheme.success,
            iconBg: remaining > 3
                ? AppTheme.warningContainer
                : AppTheme.successContainer,
            label: 'Remaining',
            value: '$remaining',
            unit: 'goals today',
            trend: remaining == 0 ? 'All done! ✓' : '$remaining to go',
            trendPositive: remaining == 0,
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String unit;
  final String trend;
  final bool trendPositive;

  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.unit,
    required this.trend,
    required this.trendPositive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.onSurface,
              fontFeatures: [const FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: AppTheme.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: trendPositive
                  ? AppTheme.successContainer
                  : AppTheme.warningContainer,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              trend,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: trendPositive ? AppTheme.success : AppTheme.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
