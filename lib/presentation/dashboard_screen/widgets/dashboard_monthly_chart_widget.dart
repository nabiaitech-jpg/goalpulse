import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class DashboardMonthlyChartWidget extends StatefulWidget {
  final List<Map<String, dynamic>> monthlyData;
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;

  const DashboardMonthlyChartWidget({
    super.key,
    required this.monthlyData,
    required this.selectedMonth,
    required this.onMonthChanged,
  });

  @override
  State<DashboardMonthlyChartWidget> createState() =>
      _DashboardMonthlyChartWidgetState();
}

class _DashboardMonthlyChartWidgetState
    extends State<DashboardMonthlyChartWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int? _touchedIndex;

  static const List<String> _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutQuart,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant DashboardMonthlyChartWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedMonth != widget.selectedMonth ||
        oldWidget.monthlyData != widget.monthlyData) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _calcAvg() {
    if (widget.monthlyData.isEmpty) return 0.0;
    double totalPct = 0;
    int count = 0;
    for (final d in widget.monthlyData) {
      final total = d['total'] as int;
      final completed = d['completed'] as int;
      if (total > 0) {
        totalPct += (completed / total) * 100;
        count++;
      }
    }
    return count == 0 ? 0 : totalPct / count;
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel =
        '${_monthNames[widget.selectedMonth.month - 1]} ${widget.selectedMonth.year}';
    final avg = _calcAvg();
    final isCurrentMonth = widget.selectedMonth.year == DateTime.now().year &&
        widget.selectedMonth.month == DateTime.now().month;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$monthLabel — Goal Completion',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    Text(
                      'Goals completed per day',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppTheme.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${avg.toStringAsFixed(1)}% avg',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Month navigator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  final prev = DateTime(
                    widget.selectedMonth.year,
                    widget.selectedMonth.month - 1,
                  );
                  widget.onMonthChanged(prev);
                },
                icon: const Icon(Icons.chevron_left_rounded, size: 22),
                color: AppTheme.primary,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              Text(
                monthLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onSurface,
                ),
              ),
              IconButton(
                onPressed: isCurrentMonth
                    ? null
                    : () {
                        final next = DateTime(
                          widget.selectedMonth.year,
                          widget.selectedMonth.month + 1,
                        );
                        widget.onMonthChanged(next);
                      },
                icon: const Icon(Icons.chevron_right_rounded, size: 22),
                color: isCurrentMonth ? AppTheme.outline : AppTheme.primary,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              if (widget.monthlyData.isEmpty) {
                return SizedBox(
                  height: 180,
                  child: Center(
                    child: Text(
                      'No goals recorded this month',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppTheme.onSurfaceMuted,
                      ),
                    ),
                  ),
                );
              }
              return SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: 8,
                    minY: 0,
                    barTouchData: BarTouchData(
                      touchCallback: (event, response) {
                        setState(() {
                          if (response?.spot != null &&
                              event is! FlTapUpEvent) {
                            _touchedIndex =
                                response!.spot!.touchedBarGroupIndex;
                          } else {
                            _touchedIndex = null;
                          }
                        });
                      },
                      touchTooltipData: BarTouchTooltipData(
                        tooltipBgColor: AppTheme.onSurface,
                        tooltipRoundedRadius: 8,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final data = widget.monthlyData[group.x.toInt()];
                          return BarTooltipItem(
                            'Day ${data['day']}\n${data['completed']}/${data['total']} goals',
                            GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 2,
                          reservedSize: 28,
                          getTitlesWidget: (v, meta) => Text(
                            '${v.toInt()}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: AppTheme.onSurfaceMuted,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 7,
                          getTitlesWidget: (v, meta) {
                            final idx = v.toInt();
                            if (idx < widget.monthlyData.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${widget.monthlyData[idx]['day']}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    color: AppTheme.onSurfaceMuted,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: 2,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: AppTheme.outlineVariant,
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: widget.monthlyData.asMap().entries.map((e) {
                      final i = e.key;
                      final d = e.value;
                      final completed =
                          (d['completed'] as int) * _animation.value;
                      final total = d['total'] as int;
                      final isTouched = _touchedIndex == i;
                      final isLow =
                          (d['completed'] as int) < (total * 0.5).round();
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: completed,
                            width: isTouched ? 10 : 7,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                            gradient: LinearGradient(
                              colors: isLow
                                  ? [
                                      AppTheme.secondary.withAlpha(179),
                                      AppTheme.secondary,
                                    ]
                                  : [
                                      AppTheme.primary.withAlpha(179),
                                      AppTheme.primary,
                                    ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ChartLegendDot(color: AppTheme.primary, label: 'On track'),
              const SizedBox(width: 16),
              _ChartLegendDot(color: AppTheme.secondary, label: 'Below 50%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartLegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: AppTheme.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}