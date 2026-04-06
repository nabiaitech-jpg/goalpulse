import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'goal_model.dart';
import '../../services/notification_service.dart';


/// Singleton SQLite helper for Goal Pulse.
///
/// - Stores all goal data exclusively on the device (no cloud sync).
/// - Equivalent to Room DB in Android Kotlin / Java.
/// - Auto-seeds initial sample data on the first launch.
class DatabaseHelper {
  static const _dbName = 'goalpulse.db';
  static const _dbVersion = 1;
  static const tableName = 'goals';

  // ─── Singleton ──────────────────────────────────────────────────────────────
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  // ─── Web Shim (Transient In-Memory for Web Prototype) ───────────────────────
  final List<Goal> _webMemoryGoals = [];
  bool _webIsSeeded = false;

  void _seedWebIfNeeded() {
    if (_webIsSeeded) return;
    final seeds = _buildSeedGoals();
    _webMemoryGoals.addAll(seeds);
    _webIsSeeded = true;
  }

  // ─── Init ────────────────────────────────────────────────────────────────────

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id        TEXT PRIMARY KEY,
        title     TEXT NOT NULL,
        description TEXT,
        date      TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime   TEXT NOT NULL,
        status    TEXT NOT NULL DEFAULT 'scheduled',
        color     INTEGER NOT NULL,
        category  TEXT NOT NULL,
        hasAlarm  INTEGER NOT NULL DEFAULT 0,
        priority  TEXT NOT NULL DEFAULT 'medium',
        tags      TEXT
      )
    ''');

    // Seed initial sample data on first launch
    await _seedInitialData(db);
  }

  // ─── Seed Data ───────────────────────────────────────────────────────────────

  Future<void> _seedInitialData(Database db) async {
    final seeds = _buildSeedGoals();
    final batch = db.batch();
    for (final goal in seeds) {
      batch.insert(tableName, goal.toMap());
    }
    await batch.commit(noResult: true);
  }

  List<Goal> _buildSeedGoals() {
    return [
      // ── March 29 ──────────────────────────────────────────────────────────
      const Goal(
        id: 'g1',
        title: 'Morning Meditation',
        description: 'Mindfulness session to start the day with clarity',
        date: '2026-03-29',
        startTime: '06:30',
        endTime: '07:00',
        status: 'completed',
        color: 0xFF5B4FE9,
        category: 'Wellness',
        hasAlarm: true,
        priority: 'high',
        tags: ['mindfulness', 'morning'],
      ),
      const Goal(
        id: 'g2',
        title: 'Read 30 Pages',
        description: 'Continue reading "Atomic Habits"',
        date: '2026-03-29',
        startTime: '07:15',
        endTime: '08:00',
        status: 'completed',
        color: 0xFF26C6A2,
        category: 'Learning',
        hasAlarm: true,
        priority: 'medium',
        tags: ['reading', 'self-growth'],
      ),
      const Goal(
        id: 'g3',
        title: 'Deep Work Sprint',
        description: 'Focus block for project deliverables — no distractions',
        date: '2026-03-29',
        startTime: '09:00',
        endTime: '11:30',
        status: 'inProgress',
        color: 0xFFFF6B6B,
        category: 'Work',
        hasAlarm: true,
        priority: 'high',
        tags: ['focus', 'deep-work'],
      ),
      const Goal(
        id: 'g4',
        title: 'Workout Session',
        description: 'Upper body strength training at the gym',
        date: '2026-03-29',
        startTime: '12:30',
        endTime: '13:30',
        status: 'scheduled',
        color: 0xFFF39C12,
        category: 'Fitness',
        hasAlarm: true,
        priority: 'medium',
        tags: ['gym', 'strength'],
      ),
      const Goal(
        id: 'g5',
        title: 'Language Practice',
        description: 'Spanish vocabulary and grammar exercises',
        date: '2026-03-29',
        startTime: '18:00',
        endTime: '18:45',
        status: 'scheduled',
        color: 0xFF9C27B0,
        category: 'Learning',
        hasAlarm: true,
        priority: 'low',
        tags: ['spanish', 'language'],
      ),
      const Goal(
        id: 'g6',
        title: 'Evening Walk',
        description: 'Relaxing 30-minute walk in the park',
        date: '2026-03-29',
        startTime: '19:00',
        endTime: '19:30',
        status: 'scheduled',
        color: 0xFF26C6A2,
        category: 'Wellness',
        hasAlarm: false,
        priority: 'low',
        tags: ['walk', 'wellness'],
      ),
      const Goal(
        id: 'g7',
        title: 'Journal Writing',
        description: 'Reflect on the day and set intentions for tomorrow',
        date: '2026-03-29',
        startTime: '21:00',
        endTime: '21:30',
        status: 'scheduled',
        color: 0xFF5B4FE9,
        category: 'Mindfulness',
        hasAlarm: false,
        priority: 'medium',
        tags: ['journaling', 'reflection'],
      ),
      // ── March 28 ──────────────────────────────────────────────────────────
      const Goal(
        id: 'g8',
        title: 'Morning Meditation',
        description: 'Mindfulness session',
        date: '2026-03-28',
        startTime: '06:30',
        endTime: '07:00',
        status: 'completed',
        color: 0xFF5B4FE9,
        category: 'Wellness',
        hasAlarm: true,
        priority: 'high',
        tags: ['mindfulness', 'morning'],
      ),
      const Goal(
        id: 'g9',
        title: 'Code Review',
        description: 'Review pull requests for team project',
        date: '2026-03-28',
        startTime: '10:00',
        endTime: '11:00',
        status: 'missed',
        color: 0xFFFF6B6B,
        category: 'Work',
        hasAlarm: true,
        priority: 'high',
        tags: ['code', 'teamwork'],
      ),
      // ── March 30 ──────────────────────────────────────────────────────────
      const Goal(
        id: 'g10',
        title: 'Yoga Flow',
        description: 'Morning yoga for flexibility and focus',
        date: '2026-03-30',
        startTime: '07:00',
        endTime: '07:45',
        status: 'scheduled',
        color: 0xFF26C6A2,
        category: 'Fitness',
        hasAlarm: true,
        priority: 'medium',
        tags: ['yoga', 'flexibility'],
      ),
      const Goal(
        id: 'g11',
        title: 'Team Meeting',
        description: 'Weekly sync with the product team',
        date: '2026-03-30',
        startTime: '10:00',
        endTime: '11:00',
        status: 'scheduled',
        color: 0xFFFF6B6B,
        category: 'Work',
        hasAlarm: true,
        priority: 'high',
        tags: ['meeting', 'team'],
      ),
      // ── March 25 ──────────────────────────────────────────────────────────
      const Goal(
        id: 'g12',
        title: 'Portfolio Review',
        description: 'Review and update investment portfolio',
        date: '2026-03-25',
        startTime: '08:00',
        endTime: '09:00',
        status: 'completed',
        color: 0xFFF39C12,
        category: 'Finance',
        hasAlarm: true,
        priority: 'high',
        tags: ['finance', 'investing'],
      ),
      // ── March 31 ──────────────────────────────────────────────────────────
      const Goal(
        id: 'g13',
        title: 'Monthly Review',
        description: 'Review March goals and plan April objectives',
        date: '2026-03-31',
        startTime: '09:00',
        endTime: '10:30',
        status: 'scheduled',
        color: 0xFF5B4FE9,
        category: 'Planning',
        hasAlarm: true,
        priority: 'high',
        tags: ['planning', 'review'],
      ),
      const Goal(
        id: 'g14',
        title: 'Cooking New Recipe',
        description: 'Try the Thai green curry recipe',
        date: '2026-03-31',
        startTime: '18:00',
        endTime: '19:00',
        status: 'scheduled',
        color: 0xFF26C6A2,
        category: 'Lifestyle',
        hasAlarm: false,
        priority: 'low',
        tags: ['cooking', 'lifestyle'],
      ),
      // ── April 2026 extra goals ─────────────────────────────────────────────
      Goal(
        id: 'g15',
        title: 'Product Strategy',
        description: 'Define Q2 product roadmap priorities',
        date: '2026-04-01',
        startTime: '10:00',
        endTime: '11:30',
        status: 'scheduled',
        color: 0xFF5B4FE9,
        category: 'Work',
        hasAlarm: true,
        priority: 'high',
        tags: ['strategy', 'q2'],
      ),
      Goal(
        id: 'g16',
        title: 'Run 5 km',
        description: 'Outdoor run – target pace: 5:30 min/km',
        date: '2026-04-02',
        startTime: '06:30',
        endTime: '07:15',
        status: 'scheduled',
        color: 0xFF26C6A2,
        category: 'Fitness',
        hasAlarm: true,
        priority: 'medium',
        tags: ['running', 'cardio'],
      ),
      Goal(
        id: 'g17',
        title: 'Read Tech Articles',
        description: 'Stay current: read 5 curated tech articles',
        date: '2026-04-03',
        startTime: '08:00',
        endTime: '08:45',
        status: 'scheduled',
        color: 0xFF9C27B0,
        category: 'Learning',
        hasAlarm: false,
        priority: 'low',
        tags: ['reading', 'tech'],
      ),
    ];
  }


  // ─── CRUD ────────────────────────────────────────────────────────────────────

  /// Insert a new goal. Throws if a goal with the same id already exists.
  Future<void> insertGoal(Goal goal) async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      _webMemoryGoals.removeWhere((g) => g.id == goal.id);
      _webMemoryGoals.add(goal);
      return;
    }
    final db = await database;
    await db.insert(
      tableName,
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _syncNotification(goal);
  }


  /// Get all goals sorted by date and startTime.
  Future<List<Goal>> getAllGoals() async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      final list = List<Goal>.from(_webMemoryGoals);
      list.sort((a, b) {
        int cmp = a.date.compareTo(b.date);
        if (cmp != 0) return cmp;
        return a.startTime.compareTo(b.startTime);
      });
      return list;
    }
    final db = await database;
    final rows = await db.query(
      tableName,
      orderBy: 'date ASC, startTime ASC',
    );
    return rows.map(Goal.fromMap).toList();
  }

  /// Get a single goal by its id. Returns null if not found.
  Future<Goal?> getGoalById(String id) async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      try {
        return _webMemoryGoals.firstWhere((g) => g.id == id);
      } catch (_) {
        return null;
      }
    }
    final db = await database;
    final rows =
        await db.query(tableName, where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Goal.fromMap(rows.first);
  }

  /// Get all goals for a specific date string ('yyyy-MM-dd').
  Future<List<Goal>> getGoalsByDate(String date) async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      final list = _webMemoryGoals.where((g) => g.date == date).toList();
      list.sort((a, b) => a.startTime.compareTo(b.startTime));
      return list;
    }
    final db = await database;
    final rows = await db.query(
      tableName,
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'startTime ASC',
    );
    return rows.map(Goal.fromMap).toList();
  }

  /// Get a map of { 'yyyy-MM-dd' -> count } for all dates that have goals.
  Future<Map<String, int>> getGoalCountByDate() async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      final Map<String, int> counts = {};
      for (final g in _webMemoryGoals) {
        counts[g.date] = (counts[g.date] ?? 0) + 1;
      }
      return counts;
    }
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT date, COUNT(*) as count FROM $tableName GROUP BY date',
    );
    return {
      for (final row in rows)
        row['date'] as String: (row['count'] as int? ?? 0),
    };
  }

  /// Update an existing goal's status field only.
  Future<void> updateGoalStatus(String id, String status) async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      final idx = _webMemoryGoals.indexWhere((g) => g.id == id);
      if (idx != -1) {
        final existing = _webMemoryGoals[idx];
        _webMemoryGoals[idx] = existing.copyWith(status: status);
      }
      return;
    }
    final db = await database;
    await db.update(
      tableName,
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
    
    // For status updates, we need to fetch the full goal to know if we should cancel/re-sync
    final rows = await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    if (rows.isNotEmpty) {
      _syncNotification(Goal.fromMap(rows.first));
    }
  }


  /// Full update of an existing goal.
  Future<void> updateGoal(Goal goal) async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      final idx = _webMemoryGoals.indexWhere((g) => g.id == goal.id);
      if (idx != -1) {
        _webMemoryGoals[idx] = goal;
      }
      return;
    }
    final db = await database;
    await db.update(
      tableName,
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
    _syncNotification(goal);
  }

  /// Delete a goal by id.
  Future<void> deleteGoal(String id) async {
    if (kIsWeb) {
      _seedWebIfNeeded();
      _webMemoryGoals.removeWhere((g) => g.id == id);
      return;
    }
    final db = await database;
    await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
    NotificationService().cancelAlarm(id.hashCode);
  }

  /// Close the database (call during app lifecycle disposal if needed).
  Future<void> close() async {
    if (kIsWeb) return;
    return (await database).close();
  }

  // ─── Notification Sync Logic ────────────────────────────────────────────────

  void _syncNotification(Goal goal) {
    if (kIsWeb) return;

    final ns = NotificationService();
    final int notifyId = goal.id.hashCode;

    // Only schedule if it has an alarm and is pending
    if (!goal.hasAlarm || goal.status == 'completed' || goal.status == 'missed') {
      ns.cancelAlarm(notifyId);
      return;
    }

    try {
      final dateParts = goal.date.split('-');
      final timeParts = goal.startTime.split(':');
      final actualStart = DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      DateTime scheduledTime = actualStart.subtract(const Duration(minutes: 10));
      final now = DateTime.now();

      if (scheduledTime.isBefore(now)) {
        if (actualStart.isAfter(now)) {
          // Less than 10 mins away, schedule to fire immediately or slightly after now
          scheduledTime = now.add(const Duration(seconds: 5));
        } else {
          // Start time has already passed
          return;
        }
      }

      ns.scheduleGoalAlarm(
        id: notifyId,
        title: '⏰ Goal Reminder: ${goal.title}',
        body: 'Your goal "${goal.title}" starts in 10 minutes. Let\'s do it!',
        scheduledTime: scheduledTime,
      );
    } catch (e) {
      debugPrint('Error syncing notification for goal ${goal.id}: $e');
      // Non-fatal: allow the app to continue even if notification fails
    }

  }
}

