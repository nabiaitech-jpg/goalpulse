import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/models/database_helper.dart';
import '../../data/models/goal_model.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/lottie_background_widget.dart';
import './widgets/calendar_grid_widget.dart';
import './widgets/calendar_header_widget.dart';
import './widgets/date_range_banner_widget.dart';
import './widgets/time_slot_list_widget.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with TickerProviderStateMixin {
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  bool _isRangeMode = false;

  late AnimationController _fabController;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  // ── Database-backed goal storage ──────────────────────────────────────────
  List<Goal> _goals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutQuart),
        );
    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _slideController.forward();
    _loadGoals();
  }

  @override
  void dispose() {
    _fabController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // ── Data loading from SQLite ───────────────────────────────────────────────

  Future<void> _loadGoals() async {
    try {
      setState(() => _isLoading = true);
      final goals = await DatabaseHelper.instance.getAllGoals();
      if (mounted) {
        setState(() {
          _goals = goals;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading goals into CalendarScreen: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
      // Re-throw to allow ErrorWidget.builder to catch and show details if it's a build-breaking error
      rethrow;
    }
  }

  // ── Derived data ──────────────────────────────────────────────────────────

  List<Goal> get _selectedDateGoals {
    // In range mode with both dates selected, show all goals in the range
    if (_isRangeMode && _rangeStart != null && _rangeEnd != null) {
      return _goals.where((g) {
        try {
          final d = DateTime.parse(g.date);
          final start = DateTime(
            _rangeStart!.year, _rangeStart!.month, _rangeStart!.day);
          final end = DateTime(
            _rangeEnd!.year, _rangeEnd!.month, _rangeEnd!.day,
            23, 59, 59);
          return !d.isBefore(start) && !d.isAfter(end);
        } catch (_) {
          return false;
        }
      }).toList()
        ..sort((a, b) {
          int cmp = a.date.compareTo(b.date);
          if (cmp != 0) return cmp;
          return a.startTime.compareTo(b.startTime);
        });
    }
    // Single date mode
    final dateStr =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    return _goals.where((g) => g.date == dateStr).toList()
      ..sort(
        (a, b) => a.startTime.compareTo(b.startTime),
      );
  }

  int get _completionPercentage {
    final goals = _selectedDateGoals;
    if (goals.isEmpty) return 0;
    final completed = goals.where((g) => g.status == 'completed').length;
    return ((completed / goals.length) * 100).round();
  }

  Map<String, int> get _goalCountByDate {
    final Map<String, int> counts = {};
    for (final g in _goals) {
      final date = g.date;
      counts[date] = (counts[date] ?? 0) + 1;
    }
    return counts;
  }

  // ── Event handlers ────────────────────────────────────────────────────────

  void _onDateSelected(DateTime date) {
    if (_isRangeMode) {
      setState(() {
        if (_rangeStart == null || (_rangeStart != null && _rangeEnd != null)) {
          _rangeStart = date;
          _rangeEnd = null;
        } else {
          if (date.isBefore(_rangeStart!)) {
            _rangeEnd = _rangeStart;
            _rangeStart = date;
          } else {
            _rangeEnd = date;
          }
        }
        _selectedDate = date;
      });
    } else {
      setState(() {
        _selectedDate = date;
        _rangeStart = null;
        _rangeEnd = null;
      });
    }
    _slideController.reset();
    _slideController.forward();
  }

  Future<void> _onToggleGoal(String goalId) async {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx == -1) return;

    final current = _goals[idx].status;
    final newStatus = current == 'completed' ? 'scheduled' : 'completed';

    // Persist to SQLite
    await DatabaseHelper.instance.updateGoalStatus(goalId, newStatus);

    // Update in-memory list
    setState(() {
      _goals[idx] = _goals[idx].copyWith(status: newStatus);
    });
  }

  Future<void> _onDeleteGoal(String goalId) async {
    await DatabaseHelper.instance.deleteGoal(goalId);
    _loadGoals();
  }

  void _navigateToAddGoal() {
    Navigator.pushNamed(
      context,
      AppRoutes.taskManagementScreen,
      arguments: {
        'selectedDate': _selectedDate,
        'rangeStart': _rangeStart,
        'rangeEnd': _rangeEnd,
      },
    ).then((_) => _loadGoals()); // Refresh after returning
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final List<Goal> goals = _selectedDateGoals;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Lottie animated background — calendar/schedule themed
          Positioned(
            top: -40,
            right: -40,
            child: SizedBox(
              width: 260,
              height: 260,
              child: LottieBackgroundWidget(
                animationUrl: LottieAnimations.calendar,
                opacity: 0.10,
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Lottie ambient particles bottom-left
          Positioned(
            bottom: 80,
            left: -30,
            child: SizedBox(
              width: 200,
              height: 200,
              child: LottieBackgroundWidget(
                animationUrl: LottieAnimations.particles,
                opacity: 0.08,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: _isLoading
                  ? _buildLoadingState()
                  : (isTablet
                      ? _buildTabletLayout(goals)
                      : _buildPhoneLayout(goals)),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          isTablet ? null : const AppNavigation(currentIndex: 0),
      floatingActionButton: ScaleTransition(
        scale: CurvedAnimation(
          parent: _fabController,
          curve: Curves.easeOutBack,
        ),
        child: FloatingActionButton.extended(
          onPressed: _navigateToAddGoal,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Goal'),
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 6,
        ),
      ),
    );
  }

  // ── Phone layout (fixes Android Infinite-Size crash) ──────────────────────
  //
  // Previously the CalendarGridWidget (which contains GridView with
  // shrinkWrap: true) was placed in a SliverToBoxAdapter. On some Android
  // configurations this triggers the "RenderCustomMultiChildLayoutBox received
  // an infinite size" exception because the GridView tries to measure against
  // an unbounded column inside a SliverToBoxAdapter.
  //
  // Fix: layout the calendar section as a strictly bounded widget tree.
  // The outer container is a Column inside a SafeArea. The bottom time-slot
  // list gets a bounded ListView, not a sliver embedded in another scroller.

  Widget _buildPhoneLayout(List<Goal> goals) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // ── Fixed AppBar replacement ──────────────────────────────────────
          _buildCompactHeader(),

          // ── Calendar section ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                CalendarHeaderWidget(
                  focusedMonth: _focusedMonth,
                  isRangeMode: _isRangeMode,
                  completionPercentage: _completionPercentage,
                  hasGoals: _selectedDateGoals.isNotEmpty,
                  onPrevMonth: () => setState(
                    () => _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month - 1,
                    ),
                  ),
                  onNextMonth: () => setState(
                    () => _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month + 1,
                    ),
                  ),
                  onToggleRange: () =>
                      setState(() => _isRangeMode = !_isRangeMode),
                ),
                const SizedBox(height: 12),
                CalendarGridWidget(
                  focusedMonth: _focusedMonth,
                  selectedDate: _selectedDate,
                  rangeStart: _rangeStart,
                  rangeEnd: _rangeEnd,
                  goalCountByDate: _goalCountByDate,
                  onDateSelected: _onDateSelected,
                ),
                const SizedBox(height: 8),
                if (_isRangeMode && _rangeStart != null)
                  DateRangeBannerWidget(
                    rangeStart: _rangeStart!,
                    rangeEnd: _rangeEnd,
                    onClear: () => setState(() {
                      _rangeStart = null;
                      _rangeEnd = null;
                    }),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),

          // ── Time-slot list ──────────────────────────────────────────────
          SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TimeSlotListWidget(
                  goals: goals,
                  onGoalChanged: _loadGoals,
                ),
              ),
            ),
          ),
          const SizedBox(height: 100), // FAB clearance
        ],
      ),
    );
  }

  // ── Tablet layout ─────────────────────────────────────────────────────────

  Widget _buildTabletLayout(List<Goal> goals) {
    return Row(
      children: [
        const AppNavigation(currentIndex: 0),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CalendarHeaderWidget(
                  focusedMonth: _focusedMonth,
                  isRangeMode: _isRangeMode,
                  completionPercentage: _completionPercentage,
                  hasGoals: _selectedDateGoals.isNotEmpty,
                  onPrevMonth: () => setState(
                    () => _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month - 1,
                    ),
                  ),
                  onNextMonth: () => setState(
                    () => _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month + 1,
                    ),
                  ),
                  onToggleRange: () =>
                      setState(() => _isRangeMode = !_isRangeMode),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: CalendarGridWidget(
                    focusedMonth: _focusedMonth,
                    selectedDate: _selectedDate,
                    rangeStart: _rangeStart,
                    rangeEnd: _rangeEnd,
                    goalCountByDate: _goalCountByDate,
                    onDateSelected: _onDateSelected,
                  ),
                ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isRangeMode && _rangeStart != null)
                  DateRangeBannerWidget(
                    rangeStart: _rangeStart!,
                    rangeEnd: _rangeEnd,
                    onClear: () => setState(() {
                      _rangeStart = null;
                      _rangeEnd = null;
                    }),
                  ),
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: TimeSlotListWidget(
                      goals: goals,
                      onGoalChanged: _loadGoals,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Helper widgets ────────────────────────────────────────────────────────

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primary),
    );
  }

  Widget _buildCompactHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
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
          Expanded(
            child: Text(
              'GoalPulse',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
          ),
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.dashboardScreen)
                    .then((_) => _loadGoals()),
            icon: const Icon(Icons.insights_rounded, color: AppTheme.primary),
            tooltip: 'View Dashboard',
          ),
        ],
      ),
    );
  }
}
