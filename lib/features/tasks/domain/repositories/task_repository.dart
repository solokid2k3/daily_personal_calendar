import '../entities/task.dart';

/// Abstract repository for task operations.
abstract class TaskRepository {
  Future<List<Task>> getTasksForDate(DateTime date);
  Future<List<Task>> getTodayTasks();
  Future<List<Task>> getWeekTasks();
  Future<List<Task>> getAllTasks({String? status, String? categoryId});
  Future<Task> getTask(String id);
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<Task> updateTaskStatus(String id, String status);
  Future<void> updateTaskOrder(String id, int sortOrder);
  Future<void> deleteTask(String id);
}
