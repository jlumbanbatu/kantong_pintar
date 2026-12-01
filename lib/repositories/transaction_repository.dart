import '../models/transaction_model.dart';

class TransactionRepository {
  TransactionRepository._internal();
  static final TransactionRepository instance = TransactionRepository._internal();

  final List<TransactionModel> _transactions = [
    TransactionModel(
      id: 'tx-1',
      walletId: 'wallet-cash',
      categoryId: 'cat-food',
      amount: 18000,
      type: TransactionType.expense,
      merchant: 'Kantin Kampus',
      note: 'Makan siang nasi ayam',
      occurredAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    TransactionModel(
      id: 'tx-2',
      walletId: 'wallet-ewallet',
      categoryId: 'cat-transport',
      amount: 24000,
      type: TransactionType.expense,
      merchant: 'Gojek',
      note: 'Pulang dari kampus ke kos',
      occurredAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    TransactionModel(
      id: 'tx-3',
      walletId: 'wallet-ewallet',
      categoryId: 'cat-data',
      amount: 75000,
      type: TransactionType.expense,
      merchant: 'Telkomsel',
      note: 'Paket data bulanan',
      occurredAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    TransactionModel(
      id: 'tx-4',
      walletId: 'wallet-cash',
      categoryId: 'cat-study',
      amount: 45000,
      type: TransactionType.expense,
      merchant: 'Fotokopi Kampus',
      note: 'Print materi & jilid tugas kelompok',
      occurredAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    TransactionModel(
      id: 'tx-5',
      walletId: 'wallet-ewallet',
      categoryId: 'cat-social',
      amount: 165000,
      type: TransactionType.expense,
      merchant: 'Kopi Kenangan & Hangout',
      note: 'Nugas bareng teman di kafe',
      occurredAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    TransactionModel(
      id: 'tx-6',
      walletId: 'wallet-bank',
      categoryId: 'cat-food',
      amount: 420000,
      type: TransactionType.expense,
      merchant: 'Supermarket & Warteg',
      note: 'Belanja makan minggu ini',
      occurredAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  List<TransactionModel> getAll() {
    final sorted = List<TransactionModel>.from(_transactions)
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return List.unmodifiable(sorted);
  }

  TransactionModel? getById(String id) {
    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  void add(TransactionModel transaction) {
    _transactions.add(transaction);
  }

  void update(TransactionModel updated) {
    final idx = _transactions.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _transactions[idx] = updated;
    }
  }

  void delete(String id) {
    _transactions.removeWhere((t) => t.id == id);
  }
}
