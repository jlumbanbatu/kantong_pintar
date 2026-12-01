class CategoryModel {
  final String id;
  final String? userId;
  final String name;
  final String icon;

  const CategoryModel({
    required this.id,
    this.userId,
    required this.name,
    required this.icon,
  });

  CategoryModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? icon,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
    );
  }
}
