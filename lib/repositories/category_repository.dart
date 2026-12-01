import '../models/category_model.dart';

class CategoryRepository {
  CategoryRepository._internal();
  static final CategoryRepository instance = CategoryRepository._internal();

  final List<CategoryModel> _categories = [
    const CategoryModel(id: 'cat-food', name: 'Makanan', icon: 'restaurant'),
    const CategoryModel(
      id: 'cat-transport',
      name: 'Transport',
      icon: 'directions_bus',
    ),
    const CategoryModel(id: 'cat-data', name: 'Internet & Data', icon: 'wifi'),
    const CategoryModel(id: 'cat-study', name: 'Kuliah', icon: 'menu_book'),
    const CategoryModel(id: 'cat-social', name: 'Sosial & Kafe', icon: 'groups'),
    const CategoryModel(id: 'cat-income', name: 'Uang Saku / Les', icon: 'savings'),
  ];

  List<CategoryModel> getAll() => List.unmodifiable(_categories);

  CategoryModel? getById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  void add(CategoryModel category) {
    _categories.add(category);
  }

  void update(CategoryModel updated) {
    final idx = _categories.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      _categories[idx] = updated;
    }
  }

  void delete(String id) {
    _categories.removeWhere((c) => c.id == id);
  }
}
