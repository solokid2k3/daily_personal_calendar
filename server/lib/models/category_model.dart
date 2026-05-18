/// Category model for JSON serialization / deserialization.
class CategoryModel {
  final String? id;
  final String name;
  final String color;
  final String? icon;
  final int sortOrder;
  final String? createdAt;
  final String? updatedAt;

  CategoryModel({
    this.id,
    required this.name,
    this.color = '#6C63FF',
    this.icon,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromRow(Map<String, dynamic> row) {
    return CategoryModel(
      id: row['id']?.toString(),
      name: row['name'] as String,
      color: row['color'] as String? ?? '#6C63FF',
      icon: row['icon'] as String?,
      sortOrder: row['sort_order'] as int? ?? 0,
      createdAt: row['created_at']?.toString(),
      updatedAt: row['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'icon': icon,
      'sort_order': sortOrder,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
