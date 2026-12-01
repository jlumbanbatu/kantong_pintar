import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import '../utils/formatters.dart';
import 'wallet_viewmodel.dart';

class TransactionViewModel extends ChangeNotifier {
  final TransactionRepository _repository;

  TransactionViewModel({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository.instance;

  String? _selectedCategoryFilter;

  String? get selectedCategoryFilter => _selectedCategoryFilter;

  List<TransactionModel> get allTransactions => _repository.getAll();

  List<TransactionModel> get filteredTransactions {
    if (_selectedCategoryFilter == null) return allTransactions;
    return allTransactions
        .where((tx) => tx.categoryId == _selectedCategoryFilter)
        .toList();
  }

  List<TransactionModel> get recentTransactions =>
      allTransactions.take(5).toList();

  double get totalMonthlyExpense {
    final now = DateTime.now();
    return allTransactions
        .where(
          (tx) =>
              tx.type == TransactionType.expense &&
              tx.occurredAt.year == now.year &&
              tx.occurredAt.month == now.month,
        )
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double spentForCategoryThisMonth(String categoryId) {
    final now = DateTime.now();
    return allTransactions
        .where(
          (tx) =>
              tx.type == TransactionType.expense &&
              tx.categoryId == categoryId &&
              tx.occurredAt.year == now.year &&
              tx.occurredAt.month == now.month,
        )
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  Map<String, double> get expenseByCategoryThisMonth {
    final now = DateTime.now();
    final Map<String, double> map = {};
    for (final tx in allTransactions) {
      if (tx.type == TransactionType.expense &&
          tx.occurredAt.year == now.year &&
          tx.occurredAt.month == now.month) {
        map[tx.categoryId] = (map[tx.categoryId] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  void setCategoryFilter(String? categoryId) {
    _selectedCategoryFilter = categoryId;
    notifyListeners();
  }

  void addTransaction({
    required String walletId,
    required String categoryId,
    required double amount,
    required TransactionType type,
    required String merchant,
    required String note,
    required DateTime occurredAt,
    required WalletViewModel walletViewModel,
  }) {
    final tx = TransactionModel(
      id: AppFormatters.generateUuid(),
      walletId: walletId,
      categoryId: categoryId,
      amount: amount,
      type: type,
      merchant: merchant.trim(),
      note: note.trim(),
      occurredAt: occurredAt,
    );
    _repository.add(tx);

    final delta = type == TransactionType.expense ? -amount : amount;
    walletViewModel.adjustBalance(walletId, delta);
    notifyListeners();
  }

  void updateTransaction({
    required TransactionModel oldTx,
    required TransactionModel updatedTx,
    required WalletViewModel walletViewModel,
  }) {
    final reverseDelta =
        oldTx.type == TransactionType.expense ? oldTx.amount : -oldTx.amount;
    walletViewModel.adjustBalance(oldTx.walletId, reverseDelta);

    _repository.update(updatedTx);
    final newDelta = updatedTx.type == TransactionType.expense
        ? -updatedTx.amount
        : updatedTx.amount;
    walletViewModel.adjustBalance(updatedTx.walletId, newDelta);
    notifyListeners();
  }

  void deleteTransaction({
    required TransactionModel tx,
    required WalletViewModel walletViewModel,
  }) {
    _repository.delete(tx.id);
    final reverseDelta =
        tx.type == TransactionType.expense ? tx.amount : -tx.amount;
    walletViewModel.adjustBalance(tx.walletId, reverseDelta);
    notifyListeners();
  }
}
