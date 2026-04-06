import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/lottie_background_widget.dart';
import './widgets/goal_basic_info_widget.dart';
import './widgets/goal_date_picker_widget.dart';
import './widgets/goal_form_header_widget.dart';
import './widgets/goal_list_widget.dart';
import './widgets/goal_options_widget.dart';
import './widgets/goal_time_slot_widget.dart';
import '../../data/models/database_helper.dart';
import '../../data/models/goal_model.dart';
import '../../services/notification_service.dart';

// TODO: Replace with Riverpod/Bloc for production
class TaskManagementScreen extends StatefulWidget {
  final Goal? initialGoal;
  const TaskManagementScreen({super.key, this.initialGoal});

  @override
  State<TaskManagementScreen> createState() => _TaskManagementScreenState();
}

class _TaskManagementScreenState extends State<TaskManagementScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tabController;

  // Form state
  // TODO: Replace with Riverpod/Bloc for production
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _isDateRange = false;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  bool _isTimeRange = false;
  String _selectedCategory = 'Work';
  String _selectedRepeat = 'Once';
  bool _hasAlarm = true;
  bool _isSubmitting = false;
  int _selectedColorIndex = 0;
  String? _editingGoalId;

  final List<Color> _goalColors = [
    AppTheme.primary,
    AppTheme.secondary,
    AppTheme.tertiary,
    AppTheme.warning,
    const Color(0xFF9C27B0),
    const Color(0xFF0097A7),
  ];

  static const List<String> _categories = [
    'Work',
    'Wellness',
    'Fitness',
    'Learning',
    'Finance',
    'Mindfulness',
    'Lifestyle',
    'Planning',
  ];

  static const List<String> _repeatOptions = [
    'Once',
    'Daily',
    'Weekdays',
    'Weekly',
    'Monthly',
  ];

  bool _isLoading = false;
  List<Goal> _goals = [];


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadGoals();
    if (widget.initialGoal != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _editGoal(widget.initialGoal!);
      });
    }
  }

  Future<void> _loadGoals() async {
    setState(() => _isLoading = true);
    final goals = await DatabaseHelper.instance.getAllGoals();
    if (mounted) {
      setState(() {
        _goals = goals;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final List<DateTime> targetDates = [];
      if (_isDateRange && _endDate != null) {
        DateTime current = _startDate;
        while (current.isBefore(_endDate!.add(const Duration(seconds: 1)))) {
          targetDates.add(current);
          current = current.add(const Duration(days: 1));
        }
      } else {
        targetDates.add(_startDate);
      }

      final isEdit = _editingGoalId != null;
      final notificationService = NotificationService();

      // Cancel old alarm if editing
      if (isEdit) {
        final oldAlarmId = _editingGoalId.hashCode.abs();
        try {
          await notificationService.cancelAlarm(oldAlarmId);
        } catch (e) {
          debugPrint('Error cancelling old alarm: $e');
        }
      }

      for (final date in targetDates) {
        final dateStr =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        final startStr =
            '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}';
        final endStr =
            '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}';

        final goalId = isEdit
            ? _editingGoalId!
            : 'g_${DateTime.now().millisecondsSinceEpoch}_${date.day}';

        final goal = Goal(
          id: goalId,
          title: _titleController.text,
          description: _descriptionController.text,
          date: dateStr,
          startTime: startStr,
          endTime: endStr,
          status: 'scheduled',
          color: _goalColors[_selectedColorIndex].toARGB32(),
          category: _selectedCategory,
          hasAlarm: _hasAlarm,
          priority: 'medium',
          tags: [],
        );

        if (isEdit) {
          await DatabaseHelper.instance.updateGoal(goal);
          break; // Only update the single record if editing
        } else {
          await DatabaseHelper.instance.insertGoal(goal);
        }
      }

      await _loadGoals();

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _editingGoalId = null;
      });

      _titleController.clear();
      _descriptionController.clear();
      _tabController.animateTo(1);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isEdit
                    ? 'Goal updated successfully!'
                    : 'Goal scheduled successfully!',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } catch (e) {
      debugPrint('Error in _handleSubmit: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong. Please try again.',
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } finally {
      if (mounted && _isSubmitting) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _deleteGoal(String id) async {
    await DatabaseHelper.instance.deleteGoal(id);
    if (_editingGoalId == id) {
      _resetForm();
    }
    await _loadGoals();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Goal removed',
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _editGoal(Goal goal) {
    setState(() {
      _editingGoalId = goal.id;
      _titleController.text = goal.title;
      _descriptionController.text = goal.description ?? '';
      _selectedCategory = goal.category;
      _hasAlarm = goal.hasAlarm;

      // Parse date
      final dateParts = goal.date.split('-');
      if (dateParts.length == 3) {
        _startDate = DateTime(
          int.parse(dateParts[0]),
          int.parse(dateParts[1]),
          int.parse(dateParts[2]),
        );
      }

      // Parse times
      final startParts = goal.startTime.split(':');
      if (startParts.length == 2) {
        _startTime = TimeOfDay(
          hour: int.parse(startParts[0]),
          minute: int.parse(startParts[1]),
        );
      }

      final endParts = goal.endTime.split(':');
      if (endParts.length == 2) {
        _endTime = TimeOfDay(
          hour: int.parse(endParts[0]),
          minute: int.parse(endParts[1]),
        );
      }

      // Find color index
      final goalColor = Color(goal.color);
      _selectedColorIndex = _goalColors.indexWhere(
        (c) => c.toARGB32() == goalColor.toARGB32(),
      );
      if (_selectedColorIndex == -1) _selectedColorIndex = 0;
    });

    _tabController.animateTo(0);
  }

  void _resetForm() {
    setState(() {
      _editingGoalId = null;
      _titleController.clear();
      _descriptionController.clear();
      _selectedCategory = 'Work';
      _hasAlarm = true;
      _startDate = DateTime.now();
      _selectedColorIndex = 0;
    });
  }

  void _toggleGoalStatus(String id) async {
    final goal = _goals.firstWhere((g) => g.id == id);
    final newStatus = goal.status == 'completed' ? 'scheduled' : 'completed';
    await DatabaseHelper.instance.updateGoalStatus(id, newStatus);
    await _loadGoals();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Lottie animated background — wave/ambient top-right
          Positioned(
            top: -30,
            right: -30,
            child: SizedBox(
              width: 220,
              height: 220,
              child: LottieBackgroundWidget(
                animationUrl: LottieAnimations.wave,
                opacity: 0.09,
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Lottie circles ambient bottom-left
          Positioned(
            bottom: 60,
            left: -20,
            child: SizedBox(
              width: 180,
              height: 180,
              child: LottieBackgroundWidget(
                animationUrl: LottieAnimations.circles,
                opacity: 0.07,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SafeArea(
            child: isTablet ? _buildTabletLayout() : _buildPhoneLayout(),
          ),
        ],
      ),
      bottomNavigationBar: isTablet
          ? null
          : const AppNavigation(currentIndex: 2),
    );
  }

  Widget _buildPhoneLayout() {
    return Column(
      children: [
        _buildTopBar(),
        _buildTabBar(),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_buildFormTab(), _buildGoalListTab()],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      children: [
        const AppNavigation(currentIndex: 2),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(child: _buildFormTab()),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 4,
          child: Column(
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.list_alt_rounded,
                      size: 20,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'All Goals',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildGoalListTab()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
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
            'Manage Goals',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.calendarScreen),
            icon: const Icon(
              Icons.calendar_today_outlined,
              color: AppTheme.primary,
            ),
            tooltip: 'Open Calendar',
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: AppTheme.primary,
        unselectedLabelColor: AppTheme.onSurfaceMuted,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(text: _editingGoalId != null ? 'Edit Goal' : 'Create Goal'),
          const Tab(text: 'All Goals'),
        ],
      ),
    );
  }

  Widget _buildFormTab() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GoalFormHeaderWidget(
              selectedColorIndex: _selectedColorIndex,
              goalColors: _goalColors,
              onColorSelected: (i) => setState(() => _selectedColorIndex = i),
            ),
            const SizedBox(height: 16),
            GoalBasicInfoWidget(
              titleController: _titleController,
              descriptionController: _descriptionController,
              selectedCategory: _selectedCategory,
              categories: _categories,
              onCategoryChanged: (v) => setState(() => _selectedCategory = v),
            ),
            const SizedBox(height: 16),
            GoalDatePickerWidget(
              startDate: _startDate,
              endDate: _endDate,
              isDateRange: _isDateRange,
              onStartDateChanged: (d) => setState(() => _startDate = d),
              onEndDateChanged: (d) => setState(() => _endDate = d),
              onToggleDateRange: (v) => setState(() => _isDateRange = v),
            ),
            const SizedBox(height: 16),
            GoalTimeSlotWidget(
              startTime: _startTime,
              endTime: _endTime,
              isTimeRange: _isTimeRange,
              onStartTimeChanged: (t) => setState(() => _startTime = t),
              onEndTimeChanged: (t) => setState(() => _endTime = t),
              onToggleTimeRange: (v) => setState(() => _isTimeRange = v),
            ),
            const SizedBox(height: 16),
            GoalOptionsWidget(
              selectedRepeat: _selectedRepeat,
              repeatOptions: _repeatOptions,
              hasAlarm: _hasAlarm,
              onRepeatChanged: (v) => setState(() => _selectedRepeat = v),
              onAlarmChanged: (v) => setState(() => _hasAlarm = v),
            ),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalListTab() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    return GoalListWidget(
      goals: _goals,
      onDelete: _deleteGoal,
      onToggleStatus: _toggleGoalStatus,
      onEdit: _editGoal,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: _isSubmitting ? null : _handleSubmit,
        style: FilledButton.styleFrom(
          backgroundColor: _goalColors[_selectedColorIndex],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
          shadowColor: _goalColors[_selectedColorIndex].withAlpha(102),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _isSubmitting
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Scheduling...',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _editingGoalId != null
                          ? Icons.published_with_changes_rounded
                          : Icons.add_alarm_rounded,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _editingGoalId != null ? 'Update Goal' : 'Schedule Goal',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
