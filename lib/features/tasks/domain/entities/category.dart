/// Category entity — pure domain object.
class Category {
  final String? id;
  final String name;
  final String color;
  final String? icon;
  final int sortOrder;

  const Category({
    this.id,
    required this.name,
    this.color = '#6C63FF',
    this.icon,
    this.sortOrder = 0,
  });
}
