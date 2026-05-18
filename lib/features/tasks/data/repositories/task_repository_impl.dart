import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

/// Remote implementation of TaskRepository via REST API.
class TaskRepositoryImpl implements TaskRepository {
  final Dio _dio = ApiClient.instance.dio;

  @override
  Future<List<Task>> getTodayTasks() async {
    final res = await _dio.get(ApiEndpoints.tasksToday);
    return _parseTasks(res.data);
  }

  @override
  Future<List<Task>> getWeekTasks() async {
    final res = await _dio.get(ApiEndpoints.tasksWeek);
    return _parseTasks(res.data);
  }

  @override
  Future<List<Task>> getTasksForDate(DateTime date) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final res = await _dio.get(ApiEndpoints.tasksDate(dateStr));
    return _parseTasks(res.data);
  }

  @override
  Future<List<Task>> getAllTasks({String? status, String? categoryId}) async {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    if (categoryId != null) params['category_id'] = categoryId;
    final res = await _dio.get(ApiEndpoints.tasks, queryParameters: params);
    return _parseTasks(res.data);
  }

  @override
  Future<Task> getTask(String id) async {
    final res = await _dio.get(ApiEndpoints.taskById(id));
    return TaskModel.fromJson(res.data as Map<String, dynamic>).toEntity();
  }

  @override
  Future<Task> createTask(Task task) async {
    final res = await _dio.post(ApiEndpoints.tasks, data: TaskModel.fromEntity(task));
    return TaskModel.fromJson(res.data as Map<String, dynamic>).toEntity();
  }

  @override
  Future<Task> updateTask(Task task) async {
    final res = await _dio.put(
      ApiEndpoints.taskById(task.id!),
      data: TaskModel.fromEntity(task),
    );
    return TaskModel.fromJson(res.data as Map<String, dynamic>).toEntity();
  }

  @override
  Future<Task> updateTaskStatus(String id, String status) async {
    final res = await _dio.patch(
      ApiEndpoints.taskStatus(id),
      data: {'status': status},
    );
    return TaskModel.fromJson(res.data as Map<String, dynamic>).toEntity();
  }

  @override
  Future<void> updateTaskOrder(String id, int sortOrder) async {
    await _dio.patch(
      ApiEndpoints.taskOrder(id),
      data: {'sort_order': sortOrder},
    );
  }

  @override
  Future<void> deleteTask(String id) async {
    await _dio.delete(ApiEndpoints.taskById(id));
  }

  List<Task> _parseTasks(dynamic data) {
    final list = (data['tasks'] as List?) ?? [];
    return list
        .map((j) => TaskModel.fromJson(j as Map<String, dynamic>).toEntity())
        .toList();
  }
}
