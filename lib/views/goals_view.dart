import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/goal_model.dart';
import '../utils/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/goal_viewmodel.dart';

class GoalsView extends StatelessWidget {
  const GoalsView({super.key});

  void _showGoalDialog(BuildContext context, {GoalModel? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final targetCtrl = TextEditingController(
      text: existing != null ? existing.targetAmount.round().toString() : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Buat Target Tabungan' : 'Edit Target'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Target (contoh: Laptop, Dana Darurat)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal Target (Rp)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final target = double.tryParse(targetCtrl.text);
              if (nameCtrl.text.trim().isEmpty || target == null || target <= 0) {
                return;
              }
              final goalVM = context.read<GoalViewModel>();
              final userId =
                  context.read<AuthViewModel>().currentUser?.id ?? 'user-1';
              if (existing == null) {
                goalVM.addGoal(
                  userId: userId,
                  name: nameCtrl.text,
                  targetAmount: target,
                  deadline: DateTime.now().add(const Duration(days: 60)),
                );
              } else {
                goalVM.updateGoal(
                  existing.copyWith(
                    name: nameCtrl.text.trim(),
                    targetAmount: target,
                  ),
                );
              }
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showDepositDialog(BuildContext context, GoalModel goal) {
    final amountCtrl = TextEditingController(text: '50000');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Setor ke ${goal.name}'),
        content: TextField(
          controller: amountCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nominal Setoran (Rp)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text);
              if (amt != null && amt > 0) {
                context.read<GoalViewModel>().depositToGoal(goal, amt);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Setor'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalViewModel>(
      builder: (context, goalVM, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: () => _showGoalDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Target Baru'),
              ),
            ),
            const SizedBox(height: 12),
            ...goalVM.goals.map((goal) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              goal.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _showDepositDialog(context, goal),
                            icon: const Icon(Icons.savings_outlined, size: 18),
                            label: const Text('Setor'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () =>
                                _showGoalDialog(context, existing: goal),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () => goalVM.deleteGoal(goal.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: goal.progress,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${AppFormatters.formatRupiah(goal.savedAmount)} / ${AppFormatters.formatRupiah(goal.targetAmount)} (${(goal.progress * 100).round()}%) • Target: ${AppFormatters.formatDate(goal.deadline)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
