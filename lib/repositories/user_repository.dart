import '../models/user_model.dart';

class UserRepository {
  UserRepository._internal();
  static final UserRepository instance = UserRepository._internal();

  final List<UserModel> _users = [
    const UserModel(
      id: 'user-1',
      name: 'Rani',
      email: 'rani@student.ac.id',
      passwordHash: '123456', // Simulasi lokal untuk demo MVVM
      allowanceAmount: 2500000,
      periodStartDay: 1,
    ),
  ];

  List<UserModel> getAll() => List.unmodifiable(_users);

  UserModel? findByEmail(String email) {
    try {
      return _users.firstWhere(
        (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  UserModel add(UserModel user) {
    _users.add(user);
    return user;
  }

  void update(UserModel updated) {
    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      _users[idx] = updated;
    }
  }

  void delete(String id) {
    _users.removeWhere((u) => u.id == id);
  }
}
