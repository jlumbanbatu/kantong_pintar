import 'package:flutter/foundation.dart';
import '../models/budget_model.dart';
import '../repositories/budget_repository.dart';
import '../utils/formatters.dart';
import 'transaction_viewmodel.dart';

enum BudgetAlertLevel { safe, warning70, exceeded100 }

class BudgetStatus {
  final BudgetModel budget;
  final double spent;
  final double ratio;
  final BudgetAlertLevel alertLevel;

  const BudgetStatus({
    required this.budget,
    required this.spent,
    required this.ratio,
    required this.alertLevel,
  });
}

class BudgetViewModel extends ChangeNotifier {
  final BudgetRepository _repository;

  BudgetViewModel({BudgetRepository? repository})
      : _repository = repository ?? BudgetRepository.instance;

  List<BudgetModel> get budgets => _repository.getAll();

  double get totalMonthlyBudget =>
      budgets.fold(0.0, (sum, b) => sum + b.limitAmount);

  double calculateSafeToSpendToday({
    required double monthlyAllowance,
    required double totalMonthlyExpense,
    double fixedCosts = 0,
  }) {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysLeft = (lastDayOfMonth - now.day + 1).clamp(1, 31);
    final effectiveBudget =
        totalMonthlyBudget > 0 ? totalMonthlyBudget : monthlyAllowance;
    final remaining = effectiveBudget - totalMonthlyExpense - fixedCosts;
    if (remaining <= 0) return 0;
    return remaining / daysLeft;
  }

  int get daysLeftInMonth {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
    return (lastDayOfMonth - now.day + 1).clamp(1, 31);
  }

  List<BudgetStatus> getBudgetStatuses(TransactionViewModel txViewModel) {
    return budgets.map((b) {
      final spent = txViewModel.spentForCategoryThisMonth(b.categoryId);
      final ratio = b.limitAmount > 0 ? spent / b.limitAmount : 0.0;
      BudgetAlertLevel level = BudgetAlertLevel.safe;
      if (ratio >= 1.0) {
        level = BudgetAlertLevel.exceeded100;
      } else if (ratio >= 0.7) {
        level = BudgetAlertLevel.warning70;
      }
      return BudgetStatus(
        budget: b,
        spent: spent,
        ratio: ratio,
        alertLevel: level,
      );
    }).toList();
  }

  List<BudgetStatus> getActiveAlerts(TransactionViewModel txViewModel) {
    return getBudgetStatuses(txViewModel)
        .where((s) => s.alertLevel != BudgetAlertLevel.safe)
        .toList();
  }

  void addBudget({
    required String userId,
    required String categoryId,
    required double limitAmount,
  }) {
    final now = DateTime.now();
    final period = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    _repository.add(
      BudgetModel(
        id: AppFormatters.generateUuid(),
        userId: userId,
        categoryId: categoryId,
        limitAmount: limitAmount,
        period: period,
      ),
    );
    notifyListeners();
  }

  void updateBudget(BudgetModel updated) {
    _repository.update(updated);
    notifyListeners();
  }

  void deleteBudget(String id) {
    _repository.delete(id);
    notifyListeners();
  }
}
