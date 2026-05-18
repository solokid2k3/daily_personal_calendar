import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db/database.dart';
import '../models/daily_summary_model.dart';

class AnalyticsRoutes {
  final Database _db;
  AnalyticsRoutes(this._db);

  Router get router {
    final r = Router();
    r.get('/daily/<date>', _daily);
    r.get('/weekly', _weekly);
    r.get('/monthly/<year>/<month>', _monthly);
    r.get('/trends', _trends);
    r.post('/recalculate/<date>', _recalculate);
    return r;
  }

  Future<Response> _daily(Request req, String date) async {
    try {
      final res = await _db.query('SELECT * FROM daily_summaries WHERE summary_date=@d::date', parameters: {'d': date});
      if (res.isEmpty) {
        // Auto-calculate if missing
        return await _recalculate(req, date);
      }
      return _json(DailySummaryModel.fromRow(_rowMap(res.first)).toJson());
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _weekly(Request req) async {
    try {
      final res = await _db.query(
        '''SELECT * FROM daily_summaries
           WHERE summary_date >= date_trunc('week', CURRENT_DATE)::date
             AND summary_date < (date_trunc('week', CURRENT_DATE) + interval '7 days')::date
           ORDER BY summary_date ASC''',
      );
      final list = res.map((r) => DailySummaryModel.fromRow(_rowMap(r)).toJson()).toList();

      // Compute weekly aggregates
      int totalT = 0, compT = 0, planM = 0, actM = 0;
      for (final d in list) {
        totalT += (d['total_tasks'] as int?) ?? 0;
        compT += (d['completed_tasks'] as int?) ?? 0;
        planM += (d['total_planned_min'] as int?) ?? 0;
        actM += (d['total_actual_min'] as int?) ?? 0;
      }
      final rate = totalT > 0 ? compT / totalT : 0.0;

      return _json({
        'days': list,
        'summary': {
          'total_tasks': totalT, 'completed_tasks': compT,
          'total_planned_min': planM, 'total_actual_min': actM,
          'completion_rate': rate,
        },
      });
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _monthly(Request req, String year, String month) async {
    try {
      final res = await _db.query(
        '''SELECT * FROM daily_summaries
           WHERE EXTRACT(YEAR FROM summary_date)=@y AND EXTRACT(MONTH FROM summary_date)=@m
           ORDER BY summary_date ASC''',
        parameters: {'y': int.parse(year), 'm': int.parse(month)},
      );
      final list = res.map((r) => DailySummaryModel.fromRow(_rowMap(r)).toJson()).toList();

      int totalT = 0, compT = 0, planM = 0, actM = 0;
      for (final d in list) {
        totalT += (d['total_tasks'] as int?) ?? 0;
        compT += (d['completed_tasks'] as int?) ?? 0;
        planM += (d['total_planned_min'] as int?) ?? 0;
        actM += (d['total_actual_min'] as int?) ?? 0;
      }

      return _json({
        'days': list,
        'summary': {
          'total_tasks': totalT, 'completed_tasks': compT,
          'total_planned_min': planM, 'total_actual_min': actM,
          'completion_rate': totalT > 0 ? compT / totalT : 0.0,
        },
      });
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _trends(Request req) async {
    try {
      final res = await _db.query(
        '''SELECT * FROM daily_summaries
           WHERE summary_date >= CURRENT_DATE - interval '30 days'
           ORDER BY summary_date ASC''',
      );
      final list = res.map((r) => DailySummaryModel.fromRow(_rowMap(r)).toJson()).toList();
      return _json({'trends': list, 'days': list.length});
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _recalculate(Request req, String date) async {
    try {
      final tasks = await _db.query(
        'SELECT status, duration_min, actual_min FROM tasks WHERE scheduled_date=@d::date',
        parameters: {'d': date},
      );

      int total = 0, completed = 0, cancelled = 0, planMin = 0, actMin = 0;
      for (final row in tasks) {
        final m = _rowMap(row);
        total++;
        if (m['status'] == 'done') completed++;
        if (m['status'] == 'cancelled') cancelled++;
        planMin += (m['duration_min'] as int?) ?? 0;
        actMin += (m['actual_min'] as int?) ?? 0;
      }

      final rate = total > 0 ? completed / total : 0.0;
      // Productivity score: weighted by completion + time accuracy
      final timeAcc = planMin > 0 ? (1.0 - ((actMin - planMin).abs() / planMin)).clamp(0.0, 1.0) : 1.0;
      final score = (rate * 0.7 + timeAcc * 0.3) * 100;

      await _db.query(
        '''INSERT INTO daily_summaries (summary_date,total_tasks,completed_tasks,cancelled_tasks,
             total_planned_min,total_actual_min,completion_rate,productivity_score)
           VALUES (@d::date,@tt,@ct,@cat,@pm,@am,@cr,@ps)
           ON CONFLICT (summary_date) DO UPDATE SET
             total_tasks=@tt, completed_tasks=@ct, cancelled_tasks=@cat,
             total_planned_min=@pm, total_actual_min=@am,
             completion_rate=@cr, productivity_score=@ps, updated_at=NOW()''',
        parameters: {
          'd': date, 'tt': total, 'ct': completed, 'cat': cancelled,
          'pm': planMin, 'am': actMin, 'cr': rate, 'ps': score,
        },
      );

      return _json({
        'summary_date': date, 'total_tasks': total, 'completed_tasks': completed,
        'cancelled_tasks': cancelled, 'completion_rate': rate,
        'productivity_score': score,
      });
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Map<String, dynamic> _rowMap(dynamic row) {
    final m = <String, dynamic>{};
    for (final c in row.toColumnMap().entries) { m[c.key] = c.value; }
    return m;
  }

  Response _json(Object data) => Response.ok(jsonEncode(data), headers: {'Content-Type': 'application/json'});
  Response _err(int code, String msg) => Response(code, body: jsonEncode({'error': msg}), headers: {'Content-Type': 'application/json'});
}
