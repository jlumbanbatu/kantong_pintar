enum TransactionType { expense, income }

class TransactionModel {
  final String id;
  final String walletId;
  final String categoryId;
  final double amount;
  final TransactionType type;
  final String merchant;
  final String note;
  final DateTime occurredAt;

  const TransactionModel({
    required this.id,
    required this.walletId,
    required this.categoryId,
    required this.amount,
    required this.type,
    required this.merchant,
    required this.note,
    required this.occurredAt,
  });

  TransactionModel copyWith({
    String? id,
    String? walletId,
    String? categoryId,
    double? amount,
    TransactionType? type,
    String? merchant,
    String? note,
    DateTime? occurredAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      merchant: merchant ?? this.merchant,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
    );
  }
}
