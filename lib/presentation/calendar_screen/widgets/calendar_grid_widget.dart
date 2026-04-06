import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class CalendarGridWidget extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final Map<String, int> goalCountByDate;
  final Function(DateTime) onDateSelected;

  const CalendarGridWidget({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    this.rangeStart,
    this.rangeEnd,
    required this.goalCountByDate,
    required this.onDateSelected,
  });

  static const List<String> _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month, 1);
    // Monday-based offset
    final startOffset = (firstDay.weekday - 1) % 7;
    final daysInMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month + 1,
      0,
    ).day;
    final today = DateTime.now();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(20),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Weekday headers
          Row(
            children: _weekdays
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.onSurfaceMuted,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          // Day grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 2,
              childAspectRatio: 0.85,
            ),
            itemCount: startOffset + daysInMonth,
            itemBuilder: (context, index) {
              if (index < startOffset) return const SizedBox.shrink();
              final day = index - startOffset + 1;
              final date = DateTime(focusedMonth.year, focusedMonth.month, day);
              return _DayCell(
                date: date,
                isSelected: _isSameDay(date, selectedDate),
                isToday: _isSameDay(date, today),
                isInRange: _isInRange(date),
                isRangeStart:
                    rangeStart != null && _isSameDay(date, rangeStart!),
                isRangeEnd: rangeEnd != null && _isSameDay(date, rangeEnd!),
                goalCount:
                    goalCountByDate['${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'] ??
                    0,
                onTap: () => onDateSelected(date),
              );
            },
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInRange(DateTime date) {
    if (rangeStart == null || rangeEnd == null) return false;
    return date.isAfter(rangeStart!) && date.isBefore(rangeEnd!);
  }
}

class _DayCell extends StatefulWidget {
  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final bool isInRange;
  final bool isRangeStart;
  final bool isRangeEnd;
  final int goalCount;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.isInRange,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.goalCount,
    required this.onTap,
  });

  @override
  State<_DayCell> createState() => _DayCellState();
}

class _DayCellState extends State<_DayCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.transparent;
    Color textColor = AppTheme.onSurface;
    FontWeight fontWeight = FontWeight.w400;

    if (widget.isSelected || widget.isRangeStart || widget.isRangeEnd) {
      bgColor = AppTheme.primary;
      textColor = Colors.white;
      fontWeight = FontWeight.w700;
    } else if (widget.isInRange) {
      bgColor = AppTheme.primaryContainer;
      textColor = AppTheme.primary;
      fontWeight = FontWeight.w500;
    } else if (widget.isToday) {
      bgColor = AppTheme.surfaceVariant;
      textColor = AppTheme.primary;
      fontWeight = FontWeight.w700;
    }

    return GestureDetector(
      onTapDown: (_) => _tapController.forward(),
      onTapUp: (_) {
        _tapController.reverse();
        widget.onTap();
      },
      onTapCancel: () => _tapController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: widget.isToday && !widget.isSelected
                ? Border.all(color: AppTheme.primary, width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${widget.date.day}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: fontWeight,
                  color: textColor,
                ),
              ),
              if (widget.goalCount > 0) ...[
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.goalCount.clamp(0, 3),
                    (i) => Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color:
                            widget.isSelected ||
                                widget.isRangeStart ||
                                widget.isRangeEnd
                            ? Colors.white.withAlpha(204)
                            : AppTheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
