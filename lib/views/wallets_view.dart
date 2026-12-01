import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wallet_model.dart';
import '../utils/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/wallet_viewmodel.dart';

class WalletsView extends StatelessWidget {
  const WalletsView({super.key});

  void _showWalletDialog(BuildContext context, {WalletModel? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final balCtrl = TextEditingController(
      text: existing != null ? existing.balance.round().toString() : '',
    );
    WalletType selectedType = existing?.type ?? WalletType.eWallet;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Tambah Dompet' : 'Edit Dompet'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Dompet (contoh: Dana, Tunai)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<WalletType>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Jenis',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: WalletType.cash, child: Text('Cash')),
                  DropdownMenuItem(
                    value: WalletType.eWallet,
                    child: Text('E-Wallet'),
                  ),
                  DropdownMenuItem(value: WalletType.bank, child: Text('Bank')),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedType = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: balCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Saldo (Rp)',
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
                final bal = double.tryParse(balCtrl.text);
                if (nameCtrl.text.trim().isEmpty || bal == null) return;
                final walletVM = context.read<WalletViewModel>();
                final userId =
                    context.read<AuthViewModel>().currentUser?.id ?? 'user-1';
                if (existing == null) {
                  walletVM.addWallet(
                    userId: userId,
                    name: nameCtrl.text,
                    type: selectedType,
                    balance: bal,
                  );
                } else {
                  walletVM.updateWallet(
                    existing.copyWith(
                      name: nameCtrl.text.trim(),
                      type: selectedType,
                      balance: bal,
                    ),
                  );
                }
                Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletViewModel>(
      builder: (context, walletVM, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${AppFormatters.formatRupiah(walletVM.totalBalance)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showWalletDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Dompet'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...walletVM.wallets.map((w) {
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      w.type == WalletType.cash
                          ? Icons.money
                          : w.type == WalletType.eWallet
                              ? Icons.smartphone
                              : Icons.account_balance,
                    ),
                  ),
                  title: Text(w.name),
                  subtitle: Text(w.typeLabel),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppFormatters.formatRupiah(w.balance),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () =>
                            _showWalletDialog(context, existing: w),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => walletVM.deleteWallet(w.id),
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
