import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../utils/formatters.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/transaction_viewmodel.dart';
import '../viewmodels/wallet_viewmodel.dart';
import 'add_edit_transaction_view.dart';

class TransactionsView extends StatelessWidget {
  const TransactionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<TransactionViewModel, CategoryViewModel, WalletViewModel>(
      builder: (context, txVM, catVM, walletVM, _) {
        final txs = txVM.filteredTransactions;
        return Column(
          children: [
            // Filter chips kategori
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Semua'),
                    selected: txVM.selectedCategoryFilter == null,
                    onSelected: (_) => txVM.setCategoryFilter(null),
                  ),
                  const SizedBox(width: 8),
                  ...catVM.categories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat.name),
                        selected: txVM.selectedCategoryFilter == cat.id,
                        onSelected: (_) => txVM.setCategoryFilter(cat.id),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Expanded(
              child: txs.isEmpty
                  ? const Center(child: Text('Belum ada transaksi pada kategori ini.'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                      itemCount: txs.length,
                      itemBuilder: (context, index) {
                        final tx = txs[index];
                        final cat = catVM.getById(tx.categoryId);
                        final wallet = walletVM.getById(tx.walletId);
                        final isExpense = tx.type == TransactionType.expense;

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(
                                AppFormatters.iconFromName(
                                  cat?.icon ?? 'category',
                                ),
                              ),
                            ),
                            title: Text(tx.merchant),
                            subtitle: Text(
                              '${cat?.name ?? '-'} • ${wallet?.name ?? '-'} • ${AppFormatters.formatDate(tx.occurredAt)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${isExpense ? '-' : '+'}${AppFormatters.formatRupiah(tx.amount)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isExpense
                                        ? Colors.red.shade700
                                        : Colors.green.shade700,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddEditTransactionView(
                                            existingTx: tx,
                                          ),
                                        ),
                                      );
                                    } else if (value == 'delete') {
                                      txVM.deleteTransaction(
                                        tx: tx,
                                        walletViewModel: walletVM,
                                      );
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Hapus'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
