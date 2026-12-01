class BudgetModel {
  final String id;
  final String userId;
  final String categoryId;
  final double limitAmount;
  final String period;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.limitAmount,
    required this.period,
  });

  BudgetModel copyWith({
    String? id,
    String? userId,
    String? categoryId,
    double? limitAmount,
    String? period,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
      period: period ?? this.period,
    );
  }
}
