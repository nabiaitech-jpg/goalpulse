import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/lottie_background_widget.dart';
import './widgets/dashboard_completion_ring_widget.dart';
import './widgets/dashboard_kpi_row_widget.dart';
import './widgets/dashboard_monthly_chart_widget.dart';
import './widgets/dashboard_today_feed_widget.dart';
import './widgets/dashboard_weekly_trend_widget.dart';
import './widgets/end_of_day_popup_widget.dart';
import '../../data/models/database_helper.dart';
import '../../data/models/goal_model.dart';


// TODO: Replace with Riverpod/Bloc for production
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerFade;

  // Dynamic state
  int _todayCompleted = 0;
  int _todayTotal = 0;
  int _todayScheduled = 0;
  int _todayInProgress = 0;
  int _streak = 0;
  int _monthCompleted = 0;
  int _monthTotal = 0;

  // Selected date ranges
  late DateTime _selectedMonth;
  late DateTime _selectedWeekStart;

  List<Goal> _todayGoals = [];
  List<Map<String, dynamic>> _monthlyDataMaps = [];
  List<Map<String, dynamic>> _weeklyDataMaps = [];
  bool _isDataLoading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    // Week starts on Monday
    final weekday = now.weekday; // Mon=1, Sun=7
    _selectedWeekStart = now.subtract(Duration(days: weekday - 1));
    _selectedWeekStart = DateTime(
      _selectedWeekStart.year,
      _selectedWeekStart.month,
      _selectedWeekStart.day,
    );

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    _headerController.forward();
    _loadDashboardData(showEndOfDayIfNeeded: true);
  }

  Future<void> _loadDashboardData({bool showEndOfDayIfNeeded = false}) async {
    setState(() => _isDataLoading = true);

    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final allGoals = await DatabaseHelper.instance.getAllGoals();
    final todayGoals = allGoals.where((g) => g.date == todayStr).toList();

    // Today stats
    final todayCompleted =
        todayGoals.where((g) => g.status == 'completed').length;
    final todayScheduled =
        todayGoals.where((g) => g.status == 'scheduled').length;
    final todayInProgress =
        todayGoals.where((g) => g.status == 'in_progress').length;
    final todayTotal = todayGoals.length;

    // Month stats for selected month
    final monthGoals = allGoals.where((g) {
      try {
        final d = DateTime.parse(g.date);
        return d.year == _selectedMonth.year && d.month == _selectedMonth.month;
      } catch (_) {
        return false;
      }
    }).toList();
    final monthCompleted =
        monthGoals.where((g) => g.status == 'completed').length;
    final monthTotal = monthGoals.length;

    // Streak calculation
    int streak = 0;
    final Map<String, bool> completionByDate = {};
    for (var g in allGoals) {
      if (g.status == 'completed') {
        completionByDate[g.date] = true;
      }
    }
    DateTime checkDate = now;
    while (completionByDate[
            '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}'] ==
        true) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    // Monthly data for selected month chart
    final Map<int, Map<String, int>> dailyStats = {};
    for (var g in monthGoals) {
      try {
        final day = DateTime.parse(g.date).day;
        dailyStats.putIfAbsent(day, () => {'completed': 0, 'total': 0});
        dailyStats[day]!['total'] = dailyStats[day]!['total']! + 1;
        if (g.status == 'completed') {
          dailyStats[day]!['completed'] = dailyStats[day]!['completed']! + 1;
        }
      } catch (_) {}
    }
    final monthlyData = dailyStats.entries
        .map((e) => {
              'day': e.key,
              'completed': e.value['completed'],
              'total': e.value['total'],
            })
        .toList()
      ..sort((a, b) => (a['day'] as int).compareTo(b['day'] as int));

    // Weekly data for selected week
    final weeklyData = _buildWeeklyData(allGoals, _selectedWeekStart);

    if (mounted) {
      setState(() {
        _todayGoals = todayGoals;
        _todayCompleted = todayCompleted;
        _todayScheduled = todayScheduled;
        _todayInProgress = todayInProgress;
        _todayTotal = todayTotal;
        _monthCompleted = monthCompleted;
        _monthTotal = monthTotal;
        _streak = streak;
        _monthlyDataMaps = monthlyData;
        _weeklyDataMaps = weeklyData;
        _isDataLoading = false;
      });

      // Show end-of-day popup only when explicitly requested
      // (i.e., on first load from initState — NOT when user taps month/week)
      if (showEndOfDayIfNeeded) {
        final hour = DateTime.now().hour;
        final missedCount = todayGoals
            .where((g) => g.status == 'missed' || g.status == 'scheduled')
            .length;
        if (hour >= 20 && missedCount > 0) {
          // Delay slightly so the UI is fully rendered first
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) _showEndOfDayPopup(missedCount);
          });
        }
      }
    }
  }

  /// Builds 7 data points (Mon–Sun) for the selected week start.
  List<Map<String, dynamic>> _buildWeeklyData(
      List<Goal> allGoals, DateTime weekStart) {
    final List<Map<String, dynamic>> result = [];
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final dateStr =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      final dayGoals = allGoals.where((g) => g.date == dateStr).toList();
      final completed = dayGoals.where((g) => g.status == 'completed').length;
      result.add({
        'day': day.day,
        'completed': completed,
        'total': dayGoals.length,
      });
    }
    return result;
  }

  void _onMonthChanged(DateTime newMonth) {
    setState(() => _selectedMonth = newMonth);
    _loadDashboardData();
  }

  void _onWeekChanged(DateTime newWeekStart) {
    setState(() => _selectedWeekStart = newWeekStart);
    _loadDashboardData();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  void _showEndOfDayPopup(int missedCount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EndOfDayPopupWidget(
        missedCount: missedCount,
        completedCount: _todayCompleted,
        totalCount: _todayTotal,
        onDismiss: () => Navigator.pop(ctx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Lottie animated background — productivity/goal themed top-right
          Positioned(
            top: -20,
            right: -20,
            child: SizedBox(
              width: 240,
              height: 240,
              child: LottieBackgroundWidget(
                animationUrl: LottieAnimations.productivity,
                opacity: 0.09,
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Lottie pulse animation bottom-right
          Positioned(
            bottom: 60,
            right: -20,
            child: SizedBox(
              width: 180,
              height: 180,
              child: LottieBackgroundWidget(
                animationUrl: LottieAnimations.pulse,
                opacity: 0.07,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SafeArea(
            child: _isDataLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primary,
                      strokeWidth: 3,
                    ),
                  )
                : isTablet
                    ? _buildTabletLayout()
                    : _buildPhoneLayout(),
          ),
        ],
      ),
      bottomNavigationBar: isTablet
          ? null
          : const AppNavigation(currentIndex: 1),
    );
  }

  Widget _buildPhoneLayout() {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(),
        SliverToBoxAdapter(
          child: FadeTransition(
            opacity: _headerFade,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGreetingBanner(),
                  const SizedBox(height: 20),
                  DashboardCompletionRingWidget(
                    completed: _todayCompleted,
                    inProgress: _todayInProgress,
                    scheduled: _todayScheduled,
                    total: _todayTotal,
                  ),
                  const SizedBox(height: 20),
                  DashboardKpiRowWidget(
                    streak: _streak,
                    monthCompleted: _monthCompleted,
                    monthTotal: _monthTotal,
                    todayCompleted: _todayCompleted,
                    todayTotal: _todayTotal,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Today\'s Goals', Icons.today_rounded),
                  const SizedBox(height: 12),
                  DashboardTodayFeedWidget(goals: _todayGoals),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    'Monthly Progress',
                    Icons.bar_chart_rounded,
                  ),
                  const SizedBox(height: 12),
                  DashboardMonthlyChartWidget(
                    monthlyData: _monthlyDataMaps,
                    selectedMonth: _selectedMonth,
                    onMonthChanged: _onMonthChanged,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Weekly Trend', Icons.show_chart_rounded),
                  const SizedBox(height: 12),
                  DashboardWeeklyTrendWidget(
                    weeklyData: _weeklyDataMaps,
                    weekStart: _selectedWeekStart,
                    onWeekChanged: _onWeekChanged,
                  ),
                  const SizedBox(height: 16),
                  _buildLastUpdated(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      children: [
        const AppNavigation(currentIndex: 1),
        const VerticalDivider(width: 1),
        Expanded(
          child: CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _buildGreetingBanner(),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                DashboardCompletionRingWidget(
                                  completed: _todayCompleted,
                                  inProgress: _todayInProgress,
                                  scheduled: _todayScheduled,
                                  total: _todayTotal,
                                ),
                                const SizedBox(height: 16),
                                DashboardKpiRowWidget(
                                  streak: _streak,
                                  monthCompleted: _monthCompleted,
                                  monthTotal: _monthTotal,
                                  todayCompleted: _todayCompleted,
                                  todayTotal: _todayTotal,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 5,
                            child: DashboardTodayFeedWidget(
                              goals: _todayGoals,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      DashboardMonthlyChartWidget(
                        monthlyData: _monthlyDataMaps,
                        selectedMonth: _selectedMonth,
                        onMonthChanged: _onMonthChanged,
                      ),
                      const SizedBox(height: 24),
                      DashboardWeeklyTrendWidget(
                        weeklyData: _weeklyDataMaps,
                        weekStart: _selectedWeekStart,
                        onWeekChanged: _onWeekChanged,
                      ),
                      const SizedBox(height: 16),
                      _buildLastUpdated(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGreetingBanner() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning ☀️'
        : hour < 17
        ? 'Good Afternoon 🌤️'
        : 'Good Evening 🌙';
    final pct = _todayTotal == 0
        ? 0
        : ((_todayCompleted / _todayTotal) * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(89),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Lottie stars animation inside greeting banner
          Positioned(
            top: -10,
            right: -10,
            child: SizedBox(
              width: 100,
              height: 100,
              child: Lottie.network(
                LottieAnimations.stars,
                fit: BoxFit.contain,
                repeat: true,
                animate: true,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pct == 100
                          ? 'All goals complete! Amazing work! 🎉'
                          : '$pct% of today\'s goals done — keep going!',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: Colors.white.withAlpha(217),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: _todayTotal == 0
                            ? 0
                            : _todayCompleted / _todayTotal,
                        backgroundColor: Colors.white.withAlpha(64),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$pct%',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFeatures: [const FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildLastUpdated() {
    final now = DateTime.now();
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    final amPm = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final timeStr = '$hour12:$minute $amPm';
    final dateStr = '${months[now.month - 1]} ${now.day}, ${now.year}';

    return Center(
      child: Text(
        'Last updated · $dateStr · $timeStr',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          color: AppTheme.onSurfaceMuted,
        ),
      ),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppTheme.background,
      elevation: 0,
      scrolledUnderElevation: 1,
      floating: true,
      snap: true,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.track_changes_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Dashboard',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: _loadDashboardData,
          icon: const Icon(
            Icons.refresh_rounded,
            color: AppTheme.primary,
          ),
          tooltip: 'Refresh',
        ),
        IconButton(
          onPressed: () {
            final missedCount = _todayGoals
                .where((g) =>
                    g.status == 'missed' || g.status == 'scheduled')
                .length;
            _showEndOfDayPopup(missedCount);
          },
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppTheme.primary,
          ),
          tooltip: 'End of Day Summary',
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
