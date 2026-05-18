import 'dart:io';
import 'package:postgres/postgres.dart';

/// PostgreSQL connection pool wrapper.
class Database {
  late final Pool _pool;

  Database._();

  static final Database _instance = Database._();
  static Database get instance => _instance;

  Future<void> connect() async {
    final host = Platform.environment['DATABASE_HOST'] ?? 'localhost';
    final port = int.parse(Platform.environment['DATABASE_PORT'] ?? '5432');
    final dbName = Platform.environment['DATABASE_NAME'] ?? 'daily_calendar';
    final user = Platform.environment['DATABASE_USER'] ?? 'calendar_user';
    final password =
        Platform.environment['DATABASE_PASSWORD'] ?? 'calendar_pass_2024';

    final endpoint = Endpoint(
      host: host,
      port: port,
      database: dbName,
      username: user,
      password: password,
    );

    _pool = Pool.withEndpoints(
      [endpoint],
      settings: PoolSettings(
        maxConnectionCount: 10,
        sslMode: SslMode.disable,
      ),
    );

    // Test connection
    await _pool.execute('SELECT 1');
    print('✅ Connected to PostgreSQL at $host:$port/$dbName');
  }

  /// Execute a query and return rows.
  Future<Result> query(String sql, {Map<String, dynamic>? parameters}) async {
    return await _pool.execute(
      Sql.named(sql),
      parameters: parameters ?? {},
    );
  }

  /// Close all connections.
  Future<void> close() async {
    await _pool.close();
  }
}
