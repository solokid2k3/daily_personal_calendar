import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

import 'db/database.dart';
import 'routes/task_routes.dart';
import 'routes/category_routes.dart';
import 'routes/analytics_routes.dart';

void main() async {
  final db = Database.instance;

  // Connect to PostgreSQL with retry
  for (var attempt = 1; attempt <= 10; attempt++) {
    try {
      await db.connect();
      break;
    } catch (e) {
      print('⏳ DB connection attempt $attempt/10 failed: $e');
      if (attempt == 10) {
        print('❌ Could not connect to database after 10 attempts');
        exit(1);
      }
      await Future.delayed(Duration(seconds: 2));
    }
  }

  // Build router
  final app = Router();

  // Health check
  app.get('/health', (Request req) {
    return Response.ok('{"status":"ok"}', headers: {'Content-Type': 'application/json'});
  });

  // Mount feature routes
  app.mount('/api/tasks/', TaskRoutes(db).router.call);
  app.mount('/api/categories/', CategoryRoutes(db).router.call);
  app.mount('/api/analytics/', AnalyticsRoutes(db).router.call);

  // CORS middleware
  final handler = const Pipeline()
      .addMiddleware(_corsMiddleware())
      .addMiddleware(logRequests())
      .addHandler(app.call);

  final port = int.parse(Platform.environment['SERVER_PORT'] ?? '8080');
  final server = await io.serve(handler, '0.0.0.0', port);
  print('🚀 Calendar API running at http://${server.address.host}:${server.port}');
}

/// CORS middleware for Flutter desktop client.
Middleware _corsMiddleware() {
  return (Handler handler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }
      final response = await handler(request);
      return response.change(headers: _corsHeaders);
    };
  };
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization',
};
