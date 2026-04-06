import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class DashboardCompletionRingWidget extends StatefulWidget {
  final int completed;
  final int inProgress;
  final int scheduled;
  final int total;

  const DashboardCompletionRingWidget({
    super.key,
    required this.completed,
    required this.inProgress,
    required this.scheduled,
    required this.total,
  });

  @override
  State<DashboardCompletionRingWidget> createState() =>
      _DashboardCompletionRingWidgetState();
}

class _DashboardCompletionRingWidgetState
    extends State<DashboardCompletionRingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutQuart,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pct = widget.total == 0 ? 0.0 : widget.completed / widget.total;

    // Dynamic date: today's actual date
    final now = DateTime.now();
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final dateLabel = '${months[now.month - 1]} ${now.day}, ${now.year}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Pie chart ring
          SizedBox(
            width: 140,
            height: 140,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                final animPct = pct * _animation.value;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        startDegreeOffset: -90,
                        sectionsSpace: 3,
                        centerSpaceRadius: 46,
                        sections: [
                          PieChartSectionData(
                            value: (animPct * widget.total).clamp(
                              0,
                              widget.total.toDouble(),
                            ),
                            color: AppTheme.success,
                            radius: 22,
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            value: ((1 - animPct) * widget.total).clamp(
                              0,
                              widget.total.toDouble(),
                            ),
                            color: AppTheme.outlineVariant,
                            radius: 18,
                            showTitle: false,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(pct * 100).round()}%',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.onSurface,
                            fontFeatures: [const FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          'Done',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppTheme.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 20),
          // Legend
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s Progress',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppTheme.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 16),
                _LegendItem(
                  color: AppTheme.success,
                  label: 'Completed',
                  count: widget.completed,
                ),
                const SizedBox(height: 8),
                _LegendItem(
                  color: AppTheme.warning,
                  label: 'In Progress',
                  count: widget.inProgress,
                ),
                const SizedBox(height: 8),
                _LegendItem(
                  color: AppTheme.outlineVariant,
                  label: 'Scheduled',
                  count: widget.scheduled,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          '$count',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurface,
            fontFeatures: [const FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
