import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class GoalOptionsWidget extends StatelessWidget {
  final String selectedRepeat;
  final List<String> repeatOptions;
  final bool hasAlarm;
  final Function(String) onRepeatChanged;
  final Function(bool) onAlarmChanged;

  const GoalOptionsWidget({
    super.key,
    required this.selectedRepeat,
    required this.repeatOptions,
    required this.hasAlarm,
    required this.onRepeatChanged,
    required this.onAlarmChanged,
  });

  static const Map<String, IconData> _repeatIcons = {
    'Once': Icons.looks_one_rounded,
    'Daily': Icons.repeat_rounded,
    'Weekdays': Icons.work_outline_rounded,
    'Weekly': Icons.view_week_rounded,
    'Monthly': Icons.calendar_month_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text(
                'Options',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Repeat selector
          Text(
            'Repeat',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: repeatOptions.map((opt) {
                final isSelected = opt == selectedRepeat;
                return GestureDetector(
                  onTap: () => onRepeatChanged(opt),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primary
                          : AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.outline,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _repeatIcons[opt] ?? Icons.repeat_rounded,
                          size: 14,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.onSurfaceMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          opt,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          // Alarm toggle
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: hasAlarm
                  ? AppTheme.primaryContainer
                  : AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasAlarm
                    ? AppTheme.primary.withAlpha(77)
                    : AppTheme.outline,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: hasAlarm
                        ? AppTheme.primary
                        : AppTheme.onSurfaceMuted.withAlpha(38),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    hasAlarm
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    color: hasAlarm ? Colors.white : AppTheme.onSurfaceMuted,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alarm Notification',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.onSurface,
                        ),
                      ),
                      Text(
                        hasAlarm
                            ? 'You\'ll be notified 10 minutes before'
                            : 'No notification for this goal',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: hasAlarm
                              ? AppTheme.primary
                              : AppTheme.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: hasAlarm,
                  onChanged: onAlarmChanged,
                  activeThumbColor: AppTheme.primary,
                ),
              ],
            ),
          ),
          if (hasAlarm) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.warningContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.alarm_rounded,
                    size: 14,
                    color: AppTheme.warning,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Buzz alarm 10 min before start time',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
