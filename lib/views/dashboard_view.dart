import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../utils/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/budget_viewmodel.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/transaction_viewmodel.dart';
import '../viewmodels/wallet_viewmodel.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer5<AuthViewModel, WalletViewModel, TransactionViewModel,
        BudgetViewModel, CategoryViewModel>(
      builder: (context, authVM, walletVM, txVM, budgetVM, catVM, _) {
        final user = authVM.currentUser;
        final safeToSpend = budgetVM.calculateSafeToSpendToday(
          monthlyAllowance: user?.allowanceAmount ?? 2500000,
          totalMonthlyExpense: txVM.totalMonthlyExpense,
        );
        final alerts = budgetVM.getActiveAlerts(txVM);
        final recent = txVM.recentTransactions;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(
              'Halo, ${user?.name ?? 'Mahasiswa'}!',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aman Dibelanjakan Hari Ini (Safe-to-Spend)',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppFormatters.formatRupiah(safeToSpend),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sisa ${budgetVM.daysLeftInMonth} hari di bulan ini • Pengeluaran bulan ini: ${AppFormatters.formatRupiah(txVM.totalMonthlyExpense)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  child: const Icon(Icons.account_balance_wallet),
                ),
                title: const Text('Total Saldo Semua Dompet'),
                subtitle: Text('${walletVM.wallets.length} dompet aktif'),
                trailing: Text(
                  AppFormatters.formatRupiah(walletVM.totalBalance),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            if (alerts.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Peringatan Budget',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...alerts.map((status) {
                final cat = catVM.getById(status.budget.categoryId);
                final isOver = status.alertLevel == BudgetAlertLevel.exceeded100;
                return Card(
                  color: isOver ? Colors.red.shade50 : Colors.amber.shade50,
                  child: ListTile(
                    leading: Icon(
                      isOver ? Icons.error_outline : Icons.warning_amber_rounded,
                      color: isOver ? Colors.red : Colors.orange.shade800,
                    ),
                    title: Text(
                      '${cat?.name ?? 'Kategori'} mencapai ${(status.ratio * 100).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${AppFormatters.formatRupiah(status.spent)} dari batas ${AppFormatters.formatRupiah(status.budget.limitAmount)}',
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 16),
            Text(
              'Transaksi Terbaru',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (recent.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada transaksi. Tekan "Catat Cepat" untuk mulai.'),
                ),
              )
            else
              ...recent.map((tx) {
                final cat = catVM.getById(tx.categoryId);
                final isExpense = tx.type == TransactionType.expense;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        AppFormatters.iconFromName(cat?.icon ?? 'category'),
                      ),
                    ),
                    title: Text(tx.merchant),
                    subtitle: Text(
                      '${cat?.name ?? 'Umum'} • ${AppFormatters.formatDate(tx.occurredAt)}',
                    ),
                    trailing: Text(
                      '${isExpense ? '-' : '+'}${AppFormatters.formatRupiah(tx.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isExpense ? Colors.red.shade700 : Colors.green.shade700,
                      ),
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
