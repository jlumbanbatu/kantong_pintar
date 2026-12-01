import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/budget_model.dart';
import '../utils/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/budget_viewmodel.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/transaction_viewmodel.dart';

class BudgetsView extends StatelessWidget {
  const BudgetsView({super.key});

  void _showBudgetDialog(
    BuildContext context, {
    BudgetModel? existing,
  }) {
    final limitCtrl = TextEditingController(
      text: existing != null ? existing.limitAmount.round().toString() : '',
    );
    final catVM = context.read<CategoryViewModel>();
    String selectedCatId =
        existing?.categoryId ?? catVM.categories.first.id;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'Tambah Budget' : 'Edit Budget'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedCatId,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: catVM.categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedCatId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: limitCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Batas Bulanan (Rp)',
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
                    final amount = double.tryParse(limitCtrl.text);
                    if (amount == null || amount <= 0) return;
                    final budgetVM = context.read<BudgetViewModel>();
                    final userId =
                        context.read<AuthViewModel>().currentUser?.id ?? 'user-1';
                    if (existing == null) {
                      budgetVM.addBudget(
                        userId: userId,
                        categoryId: selectedCatId,
                        limitAmount: amount,
                      );
                    } else {
                      budgetVM.updateBudget(
                        existing.copyWith(
                          categoryId: selectedCatId,
                          limitAmount: amount,
                        ),
                      );
                    }
                    Navigator.pop(ctx);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<BudgetViewModel, TransactionViewModel, CategoryViewModel>(
      builder: (context, budgetVM, txVM, catVM, _) {
        final statuses = budgetVM.getBudgetStatuses(txVM);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Budget: ${AppFormatters.formatRupiah(budgetVM.totalMonthlyBudget)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showBudgetDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...statuses.map((status) {
              final cat = catVM.getById(status.budget.categoryId);
              Color barColor = Colors.teal;
              String badgeText = 'Aman';
              if (status.alertLevel == BudgetAlertLevel.exceeded100) {
                barColor = Colors.red;
                badgeText = 'Melebihi 100%!';
              } else if (status.alertLevel == BudgetAlertLevel.warning70) {
                barColor = Colors.orange;
                badgeText = 'Peringatan >= 70%';
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            AppFormatters.iconFromName(cat?.icon ?? 'category'),
                            color: barColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cat?.name ?? 'Kategori',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(
                              badgeText,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _showBudgetDialog(
                              context,
                              existing: status.budget,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () =>
                                budgetVM.deleteBudget(status.budget.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: status.ratio.clamp(0.0, 1.0),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(8),
                        color: barColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Terpakai ${AppFormatters.formatRupiah(status.spent)} / ${AppFormatters.formatRupiah(status.budget.limitAmount)} (${(status.ratio * 100).round()}%)',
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
