import 'package:flutter/foundation.dart';
import '../models/goal_model.dart';
import '../repositories/goal_repository.dart';
import '../utils/formatters.dart';

class GoalViewModel extends ChangeNotifier {
  final GoalRepository _repository;

  GoalViewModel({GoalRepository? repository})
      : _repository = repository ?? GoalRepository.instance;

  List<GoalModel> get goals => _repository.getAll();

  void addGoal({
    required String userId,
    required String name,
    required double targetAmount,
    required DateTime deadline,
  }) {
    _repository.add(
      GoalModel(
        id: AppFormatters.generateUuid(),
        userId: userId,
        name: name.trim(),
        targetAmount: targetAmount,
        savedAmount: 0,
        deadline: deadline,
      ),
    );
    notifyListeners();
  }

  void updateGoal(GoalModel updated) {
    _repository.update(updated);
    notifyListeners();
  }

  void depositToGoal(GoalModel goal, double amount) {
    if (amount <= 0) return;
    _repository.update(
      goal.copyWith(savedAmount: goal.savedAmount + amount),
    );
    notifyListeners();
  }

  void deleteGoal(String id) {
    _repository.delete(id);
    notifyListeners();
  }
}
