import 'package:intl/intl.dart';
import '../../domain/entities/task.dart';

/// Data model for Task with JSON serialization.
class TaskModel {
  final Map<String, dynamic> _json;

  TaskModel(this._json);

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(json);

  Task toEntity() {
    DateTime? parseDate(String? s) {
      if (s == null || s.isEmpty || s == 'null') return null;
      try {
        return DateTime.parse(s);
      } catch (_) {
        try {
          return DateFormat('yyyy-MM-dd').parse(s);
        } catch (_) {
          return null;
        }
      }
    }

    return Task(
      id: _json['id']?.toString(),
      title: _json['title'] as String? ?? '',
      description: _json['description'] as String?,
      categoryId: _json['category_id']?.toString(),
      priority: (_json['priority'] as num?)?.toInt() ?? 2,
      status: _json['status'] as String? ?? 'todo',
      scheduledDate: parseDate(_json['scheduled_date']?.toString()),
      scheduledTime: _json['scheduled_time']?.toString(),
      durationMin: (_json['duration_min'] as num?)?.toInt(),
      actualMin: (_json['actual_min'] as num?)?.toInt(),
      completedAt: parseDate(_json['completed_at']?.toString()),
      notifyBefore: (_json['notify_before'] as num?)?.toInt() ?? 15,
      sortOrder: (_json['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: parseDate(_json['created_at']?.toString()),
      updatedAt: parseDate(_json['updated_at']?.toString()),
    );
  }

  static Map<String, dynamic> fromEntity(Task task) {
    return {
      if (task.id != null) 'id': task.id,
      'title': task.title,
      'description': task.description,
      'category_id': task.categoryId,
      'priority': task.priority,
      'status': task.status,
      'scheduled_date': task.scheduledDate != null
          ? DateFormat('yyyy-MM-dd').format(task.scheduledDate!)
          : null,
      'scheduled_time': task.scheduledTime,
      'duration_min': task.durationMin,
      'actual_min': task.actualMin,
      'notify_before': task.notifyBefore,
      'sort_order': task.sortOrder,
    };
  }
}
