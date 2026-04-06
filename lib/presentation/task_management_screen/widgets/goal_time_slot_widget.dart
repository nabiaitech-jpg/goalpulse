import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class GoalTimeSlotWidget extends StatelessWidget {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final bool isTimeRange;
  final Function(TimeOfDay) onStartTimeChanged;
  final Function(TimeOfDay) onEndTimeChanged;
  final Function(bool) onToggleTimeRange;

  const GoalTimeSlotWidget({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.isTimeRange,
    required this.onStartTimeChanged,
    required this.onEndTimeChanged,
    required this.onToggleTimeRange,
  });

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  int _durationMinutes() {
    final startMinutes = startTime.hour * 60 + startTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;
    return endMinutes - startMinutes;
  }

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay initial,
    bool isStart,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.primary,
            onPrimary: Colors.white,
            surface: AppTheme.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      if (isStart) {
        onStartTimeChanged(picked);
      } else {
        onEndTimeChanged(picked);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dur = _durationMinutes();
    final durText = dur > 0
        ? dur >= 60
              ? '${dur ~/ 60}h ${dur % 60 > 0 ? '${dur % 60}m' : ''}'.trim()
              : '${dur}m'
        : '';

    return _TimeFormSection(
      title: 'Time Slot',
      icon: Icons.schedule_rounded,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Time Range',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.onSurfaceMuted,
            ),
          ),
          const SizedBox(width: 6),
          Switch(
            value: isTimeRange,
            onChanged: onToggleTimeRange,
            activeThumbColor: AppTheme.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _TimePickerButton(
                  label: isTimeRange ? 'Start Time' : 'Time',
                  time: _formatTime(startTime),
                  icon: Icons.schedule_rounded,
                  onTap: () => _pickTime(context, startTime, true),
                ),
              ),
              if (isTimeRange) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: AppTheme.onSurfaceMuted,
                    size: 18,
                  ),
                ),
                Expanded(
                  child: _TimePickerButton(
                    label: 'End Time',
                    time: _formatTime(endTime),
                    icon: Icons.schedule_outlined,
                    onTap: () => _pickTime(context, endTime, false),
                    isEnd: true,
                  ),
                ),
              ],
            ],
          ),
          if (isTimeRange && dur > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 14,
                    color: AppTheme.tertiary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Duration: $durText',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.tertiary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Quick time presets
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Presets',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _Preset(
                      label: 'Morning\n6–7 AM',
                      onTap: () {
                        onStartTimeChanged(const TimeOfDay(hour: 6, minute: 0));
                        onEndTimeChanged(const TimeOfDay(hour: 7, minute: 0));
                        onToggleTimeRange(true);
                      },
                    ),
                    _Preset(
                      label: 'Work\n9–11 AM',
                      onTap: () {
                        onStartTimeChanged(const TimeOfDay(hour: 9, minute: 0));
                        onEndTimeChanged(const TimeOfDay(hour: 11, minute: 0));
                        onToggleTimeRange(true);
                      },
                    ),
                    _Preset(
                      label: 'Lunch\n12–1 PM',
                      onTap: () {
                        onStartTimeChanged(
                          const TimeOfDay(hour: 12, minute: 0),
                        );
                        onEndTimeChanged(const TimeOfDay(hour: 13, minute: 0));
                        onToggleTimeRange(true);
                      },
                    ),
                    _Preset(
                      label: 'Evening\n6–7 PM',
                      onTap: () {
                        onStartTimeChanged(
                          const TimeOfDay(hour: 18, minute: 0),
                        );
                        onEndTimeChanged(const TimeOfDay(hour: 19, minute: 0));
                        onToggleTimeRange(true);
                      },
                    ),
                    _Preset(
                      label: 'Night\n9–10 PM',
                      onTap: () {
                        onStartTimeChanged(
                          const TimeOfDay(hour: 21, minute: 0),
                        );
                        onEndTimeChanged(const TimeOfDay(hour: 22, minute: 0));
                        onToggleTimeRange(true);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimePickerButton extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final VoidCallback onTap;
  final bool isEnd;

  const _TimePickerButton({
    required this.label,
    required this.time,
    required this.icon,
    required this.onTap,
    this.isEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: const Border.fromBorderSide(
            BorderSide(color: AppTheme.outline),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isEnd ? AppTheme.tertiary : AppTheme.primary,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: AppTheme.onSurfaceMuted,
                    ),
                  ),
                  Text(
                    time,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.onSurface,
                      fontFeatures: [const FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preset extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _Preset({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: const Border.fromBorderSide(
            BorderSide(color: AppTheme.outline),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TimeFormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? trailing;
  final Widget child;

  const _TimeFormSection({
    required this.title,
    required this.icon,
    this.trailing,
    required this.child,
  });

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
              Icon(icon, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
              if (trailing != null) ...[const Spacer(), trailing!],
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
