import '../models/budget_model.dart';

class BudgetRepository {
  BudgetRepository._internal();
  static final BudgetRepository instance = BudgetRepository._internal();

  static String get _currentPeriod {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  final List<BudgetModel> _budgets = [
    BudgetModel(
      id: 'bgt-food',
      userId: 'user-1',
      categoryId: 'cat-food',
      limitAmount: 600000,
      period: _currentPeriod,
    ),
    BudgetModel(
      id: 'bgt-transport',
      userId: 'user-1',
      categoryId: 'cat-transport',
      limitAmount: 250000,
      period: _currentPeriod,
    ),
    BudgetModel(
      id: 'bgt-data',
      userId: 'user-1',
      categoryId: 'cat-data',
      limitAmount: 100000,
      period: _currentPeriod,
    ),
    BudgetModel(
      id: 'bgt-social',
      userId: 'user-1',
      categoryId: 'cat-social',
      limitAmount: 200000,
      period: _currentPeriod,
    ),
  ];

  List<BudgetModel> getAll() => List.unmodifiable(_budgets);

  BudgetModel? getById(String id) {
    try {
      return _budgets.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  void add(BudgetModel budget) {
    _budgets.add(budget);
  }

  void update(BudgetModel updated) {
    final idx = _budgets.indexWhere((b) => b.id == updated.id);
    if (idx != -1) {
      _budgets[idx] = updated;
    }
  }

  void delete(String id) {
    _budgets.removeWhere((b) => b.id == id);
  }
}
