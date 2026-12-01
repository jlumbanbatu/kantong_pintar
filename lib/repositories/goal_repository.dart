import '../models/goal_model.dart';

class GoalRepository {
  GoalRepository._internal();
  static final GoalRepository instance = GoalRepository._internal();

  final List<GoalModel> _goals = [
    GoalModel(
      id: 'goal-1',
      userId: 'user-1',
      name: 'Dana Darurat Kos',
      targetAmount: 1500000,
      savedAmount: 950000,
      deadline: DateTime.now().add(const Duration(days: 60)),
    ),
    GoalModel(
      id: 'goal-2',
      userId: 'user-1',
      name: 'Upgrade RAM & SSD Laptop',
      targetAmount: 1200000,
      savedAmount: 400000,
      deadline: DateTime.now().add(const Duration(days: 90)),
    ),
  ];

  List<GoalModel> getAll() => List.unmodifiable(_goals);

  void add(GoalModel goal) {
    _goals.add(goal);
  }

  void update(GoalModel updated) {
    final idx = _goals.indexWhere((g) => g.id == updated.id);
    if (idx != -1) {
      _goals[idx] = updated;
    }
  }

  void delete(String id) {
    _goals.removeWhere((g) => g.id == id);
  }
}
