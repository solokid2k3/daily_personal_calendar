/// Task model for JSON serialization / deserialization.
class TaskModel {
  final String? id;
  final String title;
  final String? description;
  final String? categoryId;
  final int priority;
  final String status;
  final String? scheduledDate;
  final String? scheduledTime;
  final int? durationMin;
  final int? actualMin;
  final String? completedAt;
  final int notifyBefore;
  final int sortOrder;
  final String? createdAt;
  final String? updatedAt;

  TaskModel({
    this.id,
    required this.title,
    this.description,
    this.categoryId,
    this.priority = 2,
    this.status = 'todo',
    this.scheduledDate,
    this.scheduledTime,
    this.durationMin,
    this.actualMin,
    this.completedAt,
    this.notifyBefore = 15,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskModel.fromRow(Map<String, dynamic> row) {
    return TaskModel(
      id: row['id']?.toString(),
      title: row['title'] as String,
      description: row['description'] as String?,
      categoryId: row['category_id']?.toString(),
      priority: row['priority'] as int? ?? 2,
      status: row['status'] as String? ?? 'todo',
      scheduledDate: row['scheduled_date']?.toString(),
      scheduledTime: _cleanTime(row['scheduled_time']),
      durationMin: row['duration_min'] as int?,
      actualMin: row['actual_min'] as int?,
      completedAt: row['completed_at']?.toString(),
      notifyBefore: row['notify_before'] as int? ?? 15,
      sortOrder: row['sort_order'] as int? ?? 0,
      createdAt: row['created_at']?.toString(),
      updatedAt: row['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category_id': categoryId,
      'priority': priority,
      'status': status,
      'scheduled_date': scheduledDate,
      'scheduled_time': scheduledTime,
      'duration_min': durationMin,
      'actual_min': actualMin,
      'completed_at': completedAt,
      'notify_before': notifyBefore,
      'sort_order': sortOrder,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  static String? _cleanTime(dynamic value) {
    if (value == null) return null;
    var s = value.toString();
    // PostgreSQL driver wraps time as "Time(HH:MM:SS.mmm)"
    if (s.startsWith('Time(') && s.endsWith(')')) {
      s = s.substring(5, s.length - 1);
    }
    // Trim microseconds: "09:00:00.000" -> "09:00"
    final parts = s.split(':');
    if (parts.length >= 2) {
      return '${parts[0]}:${parts[1]}';
    }
    return s;
  }
}
