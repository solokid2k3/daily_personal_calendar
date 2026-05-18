import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/category.dart';

/// Remote data source for categories.
class CategoryRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<Category>> getAll() async {
    final res = await _dio.get(ApiEndpoints.categories);
    final list = (res.data['categories'] as List?) ?? [];
    return list.map((j) => _fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<Category> create(Category cat) async {
    final res = await _dio.post(ApiEndpoints.categories, data: {
      'name': cat.name,
      'color': cat.color,
      'icon': cat.icon,
      'sort_order': cat.sortOrder,
    });
    return _fromJson(res.data as Map<String, dynamic>);
  }

  Future<Category> update(Category cat) async {
    final res = await _dio.put(ApiEndpoints.categoryById(cat.id!), data: {
      'name': cat.name,
      'color': cat.color,
      'icon': cat.icon,
      'sort_order': cat.sortOrder,
    });
    return _fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _dio.delete(ApiEndpoints.categoryById(id));
  }

  Category _fromJson(Map<String, dynamic> j) => Category(
        id: j['id']?.toString(),
        name: j['name'] as String? ?? '',
        color: j['color'] as String? ?? '#6C63FF',
        icon: j['icon'] as String?,
        sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
      );
}
