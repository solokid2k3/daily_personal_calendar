/// Task entity — pure domain object with no external dependencies.
class Task {
  final String? id;
  final String title;
  final String? description;
  final String? categoryId;
  final int priority; // 1=Low, 2=Medium, 3=High, 4=Urgent
  final String status; // todo, in_progress, done, cancelled
  final DateTime? scheduledDate;
  final String? scheduledTime;
  final int? durationMin;
  final int? actualMin;
  final DateTime? completedAt;
  final int notifyBefore;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Task({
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

  bool get isDone => status == 'done';
  bool get isOverdue =>
      scheduledDate != null &&
      scheduledDate!.isBefore(DateTime.now()) &&
      !isDone &&
      status != 'cancelled';

  String get priorityLabel {
    switch (priority) {
      case 1: return 'Low';
      case 3: return 'High';
      case 4: return 'Urgent';
      default: return 'Medium';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'in_progress': return 'In Progress';
      case 'done': return 'Done';
      case 'cancelled': return 'Cancelled';
      default: return 'To Do';
    }
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryId,
    int? priority,
    String? status,
    DateTime? scheduledDate,
    String? scheduledTime,
    int? durationMin,
    int? actualMin,
    DateTime? completedAt,
    int? notifyBefore,
    int? sortOrder,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      durationMin: durationMin ?? this.durationMin,
      actualMin: actualMin ?? this.actualMin,
      completedAt: completedAt ?? this.completedAt,
      notifyBefore: notifyBefore ?? this.notifyBefore,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
