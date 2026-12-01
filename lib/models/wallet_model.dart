enum WalletType { cash, eWallet, bank }

class WalletModel {
  final String id;
  final String userId;
  final String name;
  final WalletType type;
  final double balance;

  const WalletModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.balance,
  });

  String get typeLabel {
    switch (type) {
      case WalletType.cash:
        return 'Cash';
      case WalletType.eWallet:
        return 'E-Wallet';
      case WalletType.bank:
        return 'Bank';
    }
  }

  WalletModel copyWith({
    String? id,
    String? userId,
    String? name,
    WalletType? type,
    double? balance,
  }) {
    return WalletModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
    );
  }
}
