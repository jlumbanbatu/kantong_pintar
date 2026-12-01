import 'package:flutter/foundation.dart';
import '../models/wallet_model.dart';
import '../repositories/wallet_repository.dart';
import '../utils/formatters.dart';

class WalletViewModel extends ChangeNotifier {
  final WalletRepository _repository;

  WalletViewModel({WalletRepository? repository})
      : _repository = repository ?? WalletRepository.instance;

  List<WalletModel> get wallets => _repository.getAll();

  double get totalBalance =>
      wallets.fold(0.0, (sum, wallet) => sum + wallet.balance);

  WalletModel? getById(String id) => _repository.getById(id);

  void addWallet({
    required String userId,
    required String name,
    required WalletType type,
    required double balance,
  }) {
    final wallet = WalletModel(
      id: AppFormatters.generateUuid(),
      userId: userId,
      name: name.trim(),
      type: type,
      balance: balance,
    );
    _repository.add(wallet);
    notifyListeners();
  }

  void updateWallet(WalletModel updated) {
    _repository.update(updated);
    notifyListeners();
  }

  void deleteWallet(String id) {
    _repository.delete(id);
    notifyListeners();
  }

  void adjustBalance(String walletId, double delta) {
    final wallet = _repository.getById(walletId);
    if (wallet == null) return;
    _repository.update(wallet.copyWith(balance: wallet.balance + delta));
    notifyListeners();
  }
}
