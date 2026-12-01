class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final double allowanceAmount;
  final int periodStartDay;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.allowanceAmount,
    required this.periodStartDay,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? passwordHash,
    double? allowanceAmount,
    int? periodStartDay,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      allowanceAmount: allowanceAmount ?? this.allowanceAmount,
      periodStartDay: periodStartDay ?? this.periodStartDay,
    );
  }
}
