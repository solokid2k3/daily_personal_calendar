import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db/database.dart';
import '../models/category_model.dart';

class CategoryRoutes {
  final Database _db;
  CategoryRoutes(this._db);

  Router get router {
    final r = Router();
    r.get('/', _getAll);
    r.get('/<id>', _getOne);
    r.post('/', _create);
    r.put('/<id>', _update);
    r.delete('/<id>', _delete);
    return r;
  }

  Future<Response> _getAll(Request req) async {
    try {
      final res = await _db.query('SELECT * FROM categories ORDER BY sort_order ASC, name ASC');
      final list = res.map((row) => CategoryModel.fromRow(_rowMap(row)).toJson()).toList();
      return _json({'categories': list, 'count': list.length});
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _getOne(Request req, String id) async {
    try {
      final res = await _db.query('SELECT * FROM categories WHERE id = @id::uuid', parameters: {'id': id});
      if (res.isEmpty) return _err(404, 'Not found');
      return _json(CategoryModel.fromRow(_rowMap(res.first)).toJson());
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _create(Request req) async {
    try {
      final b = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      if ((b['name'] as String?)?.trim().isEmpty ?? true) return _err(400, 'Name required');
      final res = await _db.query(
        'INSERT INTO categories (name,color,icon,sort_order) VALUES (@name,@color,@icon,@so) RETURNING *',
        parameters: {'name': b['name'], 'color': b['color'] ?? '#6C63FF', 'icon': b['icon'] ?? 'category', 'so': b['sort_order'] ?? 0},
      );
      return Response(201, body: jsonEncode(CategoryModel.fromRow(_rowMap(res.first)).toJson()), headers: {'Content-Type': 'application/json'});
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _update(Request req, String id) async {
    try {
      final b = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
      final res = await _db.query(
        'UPDATE categories SET name=@name,color=@color,icon=@icon,sort_order=@so,updated_at=NOW() WHERE id=@id::uuid RETURNING *',
        parameters: {'id': id, 'name': b['name'] ?? '', 'color': b['color'] ?? '#6C63FF', 'icon': b['icon'] ?? 'category', 'so': b['sort_order'] ?? 0},
      );
      if (res.isEmpty) return _err(404, 'Not found');
      return _json(CategoryModel.fromRow(_rowMap(res.first)).toJson());
    } catch (e) {
      return _err(500, '$e');
    }
  }

  Future<Response> _delete(Request req, String id) async {
    try {
      final res = await _db.query('DELETE FROM categories WHERE id=@id::uuid RETURNING id', parameters: {'id': id});
      if (res.isEmpty) return _err(404, 'Not found');
      return _json({'message': 'Deleted', 'id': id});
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
