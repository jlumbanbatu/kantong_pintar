import '../models/wallet_model.dart';

class WalletRepository {
  WalletRepository._internal();
  static final WalletRepository instance = WalletRepository._internal();

  final List<WalletModel> _wallets = [
    const WalletModel(
      id: 'wallet-cash',
      userId: 'user-1',
      name: 'Dompet Tunai',
      type: WalletType.cash,
      balance: 350000,
    ),
    const WalletModel(
      id: 'wallet-ewallet',
      userId: 'user-1',
      name: 'GoPay / OVO',
      type: WalletType.eWallet,
      balance: 480000,
    ),
    const WalletModel(
      id: 'wallet-bank',
      userId: 'user-1',
      name: 'Rekening BCA',
      type: WalletType.bank,
      balance: 1250000,
    ),
  ];

  List<WalletModel> getAll() => List.unmodifiable(_wallets);

  WalletModel? getById(String id) {
    try {
      return _wallets.firstWhere((w) => w.id == id);
    } catch (_) {
      return null;
    }
  }

  void add(WalletModel wallet) {
    _wallets.add(wallet);
  }

  void update(WalletModel updated) {
    final idx = _wallets.indexWhere((w) => w.id == updated.id);
    if (idx != -1) {
      _wallets[idx] = updated;
    }
  }

  void delete(String id) {
    _wallets.removeWhere((w) => w.id == id);
  }
}
