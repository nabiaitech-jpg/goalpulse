import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class CalendarHeaderWidget extends StatelessWidget {
  final DateTime focusedMonth;
  final bool isRangeMode;
  final int completionPercentage;
  /// Whether there are any goals for the currently selected date/range.
  /// Used to decide whether to show the completion badge at all.
  final bool hasGoals;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onToggleRange;

  const CalendarHeaderWidget({
    super.key,
    required this.focusedMonth,
    required this.isRangeMode,
    required this.completionPercentage,
    this.hasGoals = false,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onToggleRange,
  });

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _months[focusedMonth.month - 1],
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.onSurface,
                        ),
                      ),
                      Text(
                        focusedMonth.year.toString(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  if (hasGoals)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.successContainer.withAlpha(204),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.success.withAlpha(51)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              value: completionPercentage / 100,
                              strokeWidth: 2.5,
                              backgroundColor: AppTheme.success.withAlpha(51),
                              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.success),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$completionPercentage%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
        ),
        // Range mode toggle
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isRangeMode
                ? AppTheme.primaryContainer
                : AppTheme.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isRangeMode
                  ? AppTheme.primary.withAlpha(102)
                  : AppTheme.outline,
              width: 1,
            ),
          ),
          child: InkWell(
            onTap: onToggleRange,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.date_range_rounded,
                    size: 16,
                    color: isRangeMode
                        ? AppTheme.primary
                        : AppTheme.onSurfaceMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Range',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isRangeMode
                          ? AppTheme.primary
                          : AppTheme.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Month navigation
        _NavButton(icon: Icons.chevron_left_rounded, onTap: onPrevMonth),
        const SizedBox(width: 4),
        _NavButton(icon: Icons.chevron_right_rounded, onTap: onNextMonth),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      splashColor: AppTheme.primary.withAlpha(26),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.outline),
        ),
        child: Icon(icon, color: AppTheme.onSurface, size: 20),
      ),
    );
  }
}
