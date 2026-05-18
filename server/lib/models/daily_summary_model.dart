/// Daily summary model for performance analytics.
class DailySummaryModel {
  final String? id;
  final String summaryDate;
  final int totalTasks;
  final int completedTasks;
  final int cancelledTasks;
  final int totalPlannedMin;
  final int totalActualMin;
  final double completionRate;
  final double productivityScore;
  final String? createdAt;
  final String? updatedAt;

  DailySummaryModel({
    this.id,
    required this.summaryDate,
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.cancelledTasks = 0,
    this.totalPlannedMin = 0,
    this.totalActualMin = 0,
    this.completionRate = 0.0,
    this.productivityScore = 0.0,
    this.createdAt,
    this.updatedAt,
  });

  factory DailySummaryModel.fromRow(Map<String, dynamic> row) {
    return DailySummaryModel(
      id: row['id']?.toString(),
      summaryDate: row['summary_date']?.toString() ?? '',
      totalTasks: row['total_tasks'] as int? ?? 0,
      completedTasks: row['completed_tasks'] as int? ?? 0,
      cancelledTasks: row['cancelled_tasks'] as int? ?? 0,
      totalPlannedMin: row['total_planned_min'] as int? ?? 0,
      totalActualMin: row['total_actual_min'] as int? ?? 0,
      completionRate: (row['completion_rate'] as num?)?.toDouble() ?? 0.0,
      productivityScore:
          (row['productivity_score'] as num?)?.toDouble() ?? 0.0,
      createdAt: row['created_at']?.toString(),
      updatedAt: row['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'summary_date': summaryDate,
      'total_tasks': totalTasks,
      'completed_tasks': completedTasks,
      'cancelled_tasks': cancelledTasks,
      'total_planned_min': totalPlannedMin,
      'total_actual_min': totalActualMin,
      'completion_rate': completionRate,
      'productivity_score': productivityScore,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
