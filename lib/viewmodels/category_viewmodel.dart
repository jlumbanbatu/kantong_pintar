import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import '../utils/formatters.dart';

class CategoryViewModel extends ChangeNotifier {
  final CategoryRepository _repository;

  CategoryViewModel({CategoryRepository? repository})
      : _repository = repository ?? CategoryRepository.instance;

  List<CategoryModel> get categories => _repository.getAll();

  CategoryModel? getById(String id) => _repository.getById(id);

  void addCategory({
    String? userId,
    required String name,
    required String icon,
  }) {
    _repository.add(
      CategoryModel(
        id: AppFormatters.generateUuid(),
        userId: userId,
        name: name.trim(),
        icon: icon,
      ),
    );
    notifyListeners();
  }

  void updateCategory(CategoryModel updated) {
    _repository.update(updated);
    notifyListeners();
  }

  void deleteCategory(String id) {
    _repository.delete(id);
    notifyListeners();
  }

  String? suggestCategoryId(String merchantText) {
    final text = merchantText.toLowerCase();
    if (text.contains('kantin') ||
        text.contains('warteg') ||
        text.contains('makan') ||
        text.contains('ayam') ||
        text.contains('nasi')) {
      return 'cat-food';
    }
    if (text.contains('gojek') ||
        text.contains('grab') ||
        text.contains('bensin') ||
        text.contains('parkir') ||
        text.contains('bus')) {
      return 'cat-transport';
    }
    if (text.contains('telkomsel') ||
        text.contains('kuota') ||
        text.contains('wifi') ||
        text.contains('pulsa')) {
      return 'cat-data';
    }
    if (text.contains('print') ||
        text.contains('fotokopi') ||
        text.contains('buku') ||
        text.contains('skripsi')) {
      return 'cat-study';
    }
    if (text.contains('kopi') ||
        text.contains('kafe') ||
        text.contains('bioskop') ||
        text.contains('hangout')) {
      return 'cat-social';
    }
    return null;
  }
}
