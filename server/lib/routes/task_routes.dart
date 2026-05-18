import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db/database.dart';
import '../models/task_model.dart';

/// REST routes for task CRUD operations.
class TaskRoutes {
  final Database _db;

  TaskRoutes(this._db);

  Router get router {
    final router = Router();

    router.get('/today', _getTodayTasks);
    router.get('/week', _getWeekTasks);
    router.get('/date/<date>', _getTasksByDate);
    router.get('/<id>', _getTask);
    router.get('/', _getAllTasks);
    router.post('/', _createTask);
    router.put('/<id>', _updateTask);
    router.patch('/<id>/status', _updateTaskStatus);
    router.patch('/<id>/order', _updateTaskOrder);
    router.delete('/<id>', _deleteTask);

    return router;
  }

  // GET /api/tasks
  Future<Response> _getAllTasks(Request request) async {
    try {
      final status = request.url.queryParameters['status'];
      final categoryId = request.url.queryParameters['category_id'];

      var sql = 'SELECT * FROM tasks';
      final conditions = <String>[];
      final params = <String, dynamic>{};

      if (status != null) {
        conditions.add('status = @status');
        params['status'] = status;
      }
      if (categoryId != null) {
        conditions.add('category_id = @categoryId::uuid');
        params['categoryId'] = categoryId;
      }

      if (conditions.isNotEmpty) {
        sql += ' WHERE ${conditions.join(' AND ')}';
      }
      sql += ' ORDER BY scheduled_date ASC NULLS LAST, sort_order ASC, created_at DESC';

      final result = await _db.query(sql, parameters: params);
      final tasks = result.map((row) {
        final map = <String, dynamic>{};
        for (final col in row.toColumnMap().entries) {
          map[col.key] = col.value;
        }
        return TaskModel.fromRow(map).toJson();
      }).toList();

      return Response.ok(
        jsonEncode({'tasks': tasks, 'count': tasks.length}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to fetch tasks: $e');
    }
  }

  // GET /api/tasks/today
  Future<Response> _getTodayTasks(Request request) async {
    try {
      final result = await _db.query(
        'SELECT * FROM tasks WHERE scheduled_date = CURRENT_DATE ORDER BY sort_order ASC, scheduled_time ASC NULLS LAST',
      );
      final tasks = result.map((row) {
        final map = <String, dynamic>{};
        for (final col in row.toColumnMap().entries) {
          map[col.key] = col.value;
        }
        return TaskModel.fromRow(map).toJson();
      }).toList();

      return Response.ok(
        jsonEncode({'tasks': tasks, 'count': tasks.length}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to fetch today\'s tasks: $e');
    }
  }

  // GET /api/tasks/week
  Future<Response> _getWeekTasks(Request request) async {
    try {
      final result = await _db.query(
        '''SELECT * FROM tasks
           WHERE scheduled_date >= date_trunc('week', CURRENT_DATE)
             AND scheduled_date < date_trunc('week', CURRENT_DATE) + interval '7 days'
           ORDER BY scheduled_date ASC, sort_order ASC, scheduled_time ASC NULLS LAST''',
      );
      final tasks = result.map((row) {
        final map = <String, dynamic>{};
        for (final col in row.toColumnMap().entries) {
          map[col.key] = col.value;
        }
        return TaskModel.fromRow(map).toJson();
      }).toList();

      return Response.ok(
        jsonEncode({'tasks': tasks, 'count': tasks.length}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to fetch week tasks: $e');
    }
  }

  // GET /api/tasks/date/<date>
  Future<Response> _getTasksByDate(Request request, String date) async {
    try {
      final result = await _db.query(
        'SELECT * FROM tasks WHERE scheduled_date = @date::date ORDER BY sort_order ASC, scheduled_time ASC NULLS LAST',
        parameters: {'date': date},
      );
      final tasks = result.map((row) {
        final map = <String, dynamic>{};
        for (final col in row.toColumnMap().entries) {
          map[col.key] = col.value;
        }
        return TaskModel.fromRow(map).toJson();
      }).toList();

      return Response.ok(
        jsonEncode({'tasks': tasks, 'count': tasks.length}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to fetch tasks for date: $e');
    }
  }

  // GET /api/tasks/:id
  Future<Response> _getTask(Request request, String id) async {
    try {
      final result = await _db.query(
        'SELECT * FROM tasks WHERE id = @id::uuid',
        parameters: {'id': id},
      );

      if (result.isEmpty) {
        return _errorResponse(404, 'Task not found');
      }

      final map = <String, dynamic>{};
      for (final col in result.first.toColumnMap().entries) {
        map[col.key] = col.value;
      }

      return Response.ok(
        jsonEncode(TaskModel.fromRow(map).toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to fetch task: $e');
    }
  }

  // POST /api/tasks
  Future<Response> _createTask(Request request) async {
    try {
      final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final title = body['title'] as String?;

      if (title == null || title.trim().isEmpty) {
        return _errorResponse(400, 'Title is required');
      }

      final result = await _db.query(
        '''INSERT INTO tasks (title, description, category_id, priority, status,
             scheduled_date, scheduled_time, duration_min, notify_before, sort_order)
           VALUES (@title, @description,
             ${body['category_id'] != null ? "@categoryId::uuid" : "NULL"},
             @priority, @status,
             ${body['scheduled_date'] != null ? "@scheduledDate::date" : "NULL"},
             ${body['scheduled_time'] != null ? "@scheduledTime::time" : "NULL"},
             @durationMin, @notifyBefore, @sortOrder)
           RETURNING *''',
        parameters: {
          'title': title.trim(),
          'description': body['description'] as String?,
          if (body['category_id'] != null) 'categoryId': body['category_id'],
          'priority': body['priority'] as int? ?? 2,
          'status': body['status'] as String? ?? 'todo',
          if (body['scheduled_date'] != null) 'scheduledDate': body['scheduled_date'],
          if (body['scheduled_time'] != null) 'scheduledTime': body['scheduled_time'],
          'durationMin': body['duration_min'] as int?,
          'notifyBefore': body['notify_before'] as int? ?? 15,
          'sortOrder': body['sort_order'] as int? ?? 0,
        },
      );

      final map = <String, dynamic>{};
      for (final col in result.first.toColumnMap().entries) {
        map[col.key] = col.value;
      }

      return Response(201,
        body: jsonEncode(TaskModel.fromRow(map).toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to create task: $e');
    }
  }

  // PUT /api/tasks/:id
  Future<Response> _updateTask(Request request, String id) async {
    try {
      final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;

      final result = await _db.query(
        '''UPDATE tasks SET
             title = @title,
             description = @description,
             category_id = ${body['category_id'] != null ? "@categoryId::uuid" : "NULL"},
             priority = @priority,
             status = @status,
             scheduled_date = ${body['scheduled_date'] != null ? "@scheduledDate::date" : "NULL"},
             scheduled_time = ${body['scheduled_time'] != null ? "@scheduledTime::time" : "NULL"},
             duration_min = @durationMin,
             actual_min = @actualMin,
             notify_before = @notifyBefore,
             sort_order = @sortOrder,
             updated_at = NOW()
           WHERE id = @id::uuid
           RETURNING *''',
        parameters: {
          'id': id,
          'title': body['title'] as String? ?? '',
          'description': body['description'] as String?,
          if (body['category_id'] != null) 'categoryId': body['category_id'],
          'priority': body['priority'] as int? ?? 2,
          'status': body['status'] as String? ?? 'todo',
          if (body['scheduled_date'] != null) 'scheduledDate': body['scheduled_date'],
          if (body['scheduled_time'] != null) 'scheduledTime': body['scheduled_time'],
          'durationMin': body['duration_min'] as int?,
          'actualMin': body['actual_min'] as int?,
          'notifyBefore': body['notify_before'] as int? ?? 15,
          'sortOrder': body['sort_order'] as int? ?? 0,
        },
      );

      if (result.isEmpty) {
        return _errorResponse(404, 'Task not found');
      }

      final map = <String, dynamic>{};
      for (final col in result.first.toColumnMap().entries) {
        map[col.key] = col.value;
      }

      return Response.ok(
        jsonEncode(TaskModel.fromRow(map).toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to update task: $e');
    }
  }

  // PATCH /api/tasks/:id/status
  Future<Response> _updateTaskStatus(Request request, String id) async {
    try {
      final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final status = body['status'] as String?;

      if (status == null) {
        return _errorResponse(400, 'Status is required');
      }

      final validStatuses = ['todo', 'in_progress', 'done', 'cancelled'];
      if (!validStatuses.contains(status)) {
        return _errorResponse(400, 'Invalid status. Must be one of: ${validStatuses.join(", ")}');
      }

      // If marking as done, also set completed_at
      final completedClause = status == 'done'
          ? ', completed_at = NOW()'
          : status == 'todo'
              ? ', completed_at = NULL'
              : '';

      final result = await _db.query(
        '''UPDATE tasks SET status = @status $completedClause, updated_at = NOW()
           WHERE id = @id::uuid RETURNING *''',
        parameters: {'id': id, 'status': status},
      );

      if (result.isEmpty) {
        return _errorResponse(404, 'Task not found');
      }

      final map = <String, dynamic>{};
      for (final col in result.first.toColumnMap().entries) {
        map[col.key] = col.value;
      }

      return Response.ok(
        jsonEncode(TaskModel.fromRow(map).toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to update task status: $e');
    }
  }

  // PATCH /api/tasks/:id/order
  Future<Response> _updateTaskOrder(Request request, String id) async {
    try {
      final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final sortOrder = body['sort_order'] as int?;

      if (sortOrder == null) {
        return _errorResponse(400, 'sort_order is required');
      }

      final result = await _db.query(
        '''UPDATE tasks SET sort_order = @sortOrder, updated_at = NOW()
           WHERE id = @id::uuid RETURNING *''',
        parameters: {'id': id, 'sortOrder': sortOrder},
      );

      if (result.isEmpty) {
        return _errorResponse(404, 'Task not found');
      }

      final map = <String, dynamic>{};
      for (final col in result.first.toColumnMap().entries) {
        map[col.key] = col.value;
      }

      return Response.ok(
        jsonEncode(TaskModel.fromRow(map).toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to update task order: $e');
    }
  }

  // DELETE /api/tasks/:id
  Future<Response> _deleteTask(Request request, String id) async {
    try {
      final result = await _db.query(
        'DELETE FROM tasks WHERE id = @id::uuid RETURNING id',
        parameters: {'id': id},
      );

      if (result.isEmpty) {
        return _errorResponse(404, 'Task not found');
      }

      return Response.ok(
        jsonEncode({'message': 'Task deleted', 'id': id}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return _errorResponse(500, 'Failed to delete task: $e');
    }
  }

  Response _errorResponse(int statusCode, String message) {
    return Response(statusCode,
      body: jsonEncode({'error': message}),
      headers: {'Content-Type': 'application/json'},
    );
  }
}
