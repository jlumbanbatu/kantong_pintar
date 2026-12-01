import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import '../utils/formatters.dart';

class AuthViewModel extends ChangeNotifier {
  final UserRepository _repository;

  AuthViewModel({UserRepository? repository})
      : _repository = repository ?? UserRepository.instance;

  UserModel? _currentUser;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;

  bool login(String email, String password) {
    _errorMessage = null;
    final user = _repository.findByEmail(email);
    if (user == null || user.passwordHash != password) {
      _errorMessage = 'Email atau password salah.';
      notifyListeners();
      return false;
    }
    _currentUser = user;
    notifyListeners();
    return true;
  }

  bool register({
    required String name,
    required String email,
    required String password,
    required double allowanceAmount,
  }) {
    _errorMessage = null;
    if (_repository.findByEmail(email) != null) {
      _errorMessage = 'Email sudah terdaftar.';
      notifyListeners();
      return false;
    }
    final newUser = UserModel(
      id: AppFormatters.generateUuid(),
      name: name.trim(),
      email: email.trim(),
      passwordHash: password,
      allowanceAmount: allowanceAmount,
      periodStartDay: 1,
    );
    _repository.add(newUser);
    _currentUser = newUser;
    notifyListeners();
    return true;
  }

  void updateAllowance(double newAllowance) {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(allowanceAmount: newAllowance);
    _repository.update(updated);
    _currentUser = updated;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}
