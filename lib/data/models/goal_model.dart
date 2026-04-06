/// Represents a single goal / task entry in the database.
/// This is the core data model for Goal Pulse.
class Goal {
  final String id;
  final String title;
  final String description;
  final String date;        // ISO format: 'yyyy-MM-dd'
  final String startTime;   // 'HH:mm'
  final String endTime;     // 'HH:mm'
  final String status;      // 'scheduled' | 'inProgress' | 'completed' | 'missed'
  final int color;          // ARGB hex integer, e.g. 0xFF5B4FE9
  final String category;    // e.g. 'Wellness', 'Work', 'Fitness', …
  final bool hasAlarm;
  final String priority;    // 'low' | 'medium' | 'high'
  final List<String> tags;  // e.g. ['focus', 'health']

  const Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.color,
    required this.category,
    required this.hasAlarm,
    required this.priority,
    required this.tags,
  });

  // ─── Map <-> Goal ────────────────────────────────────────────────────────────

  /// Convert this Goal into a map ready for SQLite insertion.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'status': status,
        'color': color,
        'category': category,
        'hasAlarm': hasAlarm ? 1 : 0,
        'priority': priority,
        'tags': tags.join(','), // Stored as comma-separated string
      };

  /// Build a Goal from a SQLite row map.
  factory Goal.fromMap(Map<String, dynamic> map) => Goal(
        id: map['id'] as String,
        title: map['title'] as String,
        description: (map['description'] as String?) ?? '',
        date: map['date'] as String,
        startTime: map['startTime'] as String,
        endTime: map['endTime'] as String,
        status: (map['status'] as String?) ?? 'scheduled',
        color: (map['color'] as int?) ?? 0xFF5B4FE9,
        category: (map['category'] as String?) ?? 'General',
        hasAlarm: ((map['hasAlarm'] as int?) ?? 0) == 1,
        priority: (map['priority'] as String?) ?? 'medium',
        tags: _parseTags(map['tags'] as String?),
      );

  static List<String> _parseTags(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    return raw.split(',').where((t) => t.isNotEmpty).toList();
  }

  /// Returns a legacy-compatible Map<String, dynamic> that mirrors the
  /// hard-coded mock data format used by CalendarScreen and its widgets.
  Map<String, dynamic> toLegacyMap() => {
        'id': id,
        'title': title,
        'description': description,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'status': status,
        'color': color,
        'category': category,
        'hasAlarm': hasAlarm,
        'priority': priority,
        'tags': tags,
      };

  /// Create a copy with overridden fields.
  Goal copyWith({
    String? id,
    String? title,
    String? description,
    String? date,
    String? startTime,
    String? endTime,
    String? status,
    int? color,
    String? category,
    bool? hasAlarm,
    String? priority,
    List<String>? tags,
  }) =>
      Goal(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        date: date ?? this.date,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        status: status ?? this.status,
        color: color ?? this.color,
        category: category ?? this.category,
        hasAlarm: hasAlarm ?? this.hasAlarm,
        priority: priority ?? this.priority,
        tags: tags ?? this.tags,
      );
}
