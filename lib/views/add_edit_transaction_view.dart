import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/transaction_viewmodel.dart';
import '../viewmodels/wallet_viewmodel.dart';

class AddEditTransactionView extends StatefulWidget {
  final TransactionModel? existingTx;

  const AddEditTransactionView({super.key, this.existingTx});

  @override
  State<AddEditTransactionView> createState() => _AddEditTransactionViewState();
}

class _AddEditTransactionViewState extends State<AddEditTransactionView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountCtrl;
  late TextEditingController _merchantCtrl;
  late TextEditingController _noteCtrl;

  late TransactionType _type;
  String? _selectedWalletId;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final tx = widget.existingTx;
    _amountCtrl = TextEditingController(
      text: tx != null ? tx.amount.round().toString() : '',
    );
    _merchantCtrl = TextEditingController(text: tx?.merchant ?? '');
    _noteCtrl = TextEditingController(text: tx?.note ?? '');
    _type = tx?.type ?? TransactionType.expense;
    _selectedWalletId = tx?.walletId;
    _selectedCategoryId = tx?.categoryId;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _merchantCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _applyTemplate(String merchant, String amount, String categoryId) {
    setState(() {
      _merchantCtrl.text = merchant;
      _amountCtrl.text = amount;
      _selectedCategoryId = categoryId;
      _type = TransactionType.expense;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTx != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Transaksi' : 'Catat Transaksi Cepat'),
      ),
      body: Consumer3<WalletViewModel, CategoryViewModel, TransactionViewModel>(
        builder: (context, walletVM, catVM, txVM, _) {
          final wallets = walletVM.wallets;
          final categories = catVM.categories;
          _selectedWalletId ??= wallets.isNotEmpty ? wallets.first.id : null;
          _selectedCategoryId ??=
              categories.isNotEmpty ? categories.first.id : null;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!isEditing) ...[
                  const Text(
                    'Template Cepat:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('Makan Kantin (15rb)'),
                        onPressed: () => _applyTemplate(
                          'Kantin Kampus',
                          '15000',
                          'cat-food',
                        ),
                      ),
                      ActionChip(
                        label: const Text('Gojek Kampus (18rb)'),
                        onPressed: () => _applyTemplate(
                          'Gojek',
                          '18000',
                          'cat-transport',
                        ),
                      ),
                      ActionChip(
                        label: const Text('Ngopi (25rb)'),
                        onPressed: () => _applyTemplate(
                          'Kopi Kenangan',
                          '25000',
                          'cat-social',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (set) => setState(() => _type = set.first),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rp)',
                    border: OutlineInputBorder(),
                    prefixText: 'Rp ',
                  ),
                  validator: (v) {
                    final parsed = double.tryParse(v ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Masukkan nominal lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _merchantCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Merchant / Tempat (otomatis pilih kategori)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    final suggested = catVM.suggestCategoryId(value);
                    if (suggested != null) {
                      setState(() => _selectedCategoryId = suggested);
                    }
                  },
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedWalletId,
                  decoration: const InputDecoration(
                    labelText: 'Dompet',
                    border: OutlineInputBorder(),
                  ),
                  items: wallets
                      .map(
                        (w) => DropdownMenuItem(
                          value: w.id,
                          child: Text('${w.name} (${w.typeLabel})'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedWalletId = v),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Kategori:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: categories.map((cat) {
                    return ChoiceChip(
                      label: Text(cat.name),
                      selected: _selectedCategoryId == cat.id,
                      onSelected: (_) =>
                          setState(() => _selectedCategoryId = cat.id),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    if (_selectedWalletId == null || _selectedCategoryId == null) {
                      return;
                    }
                    final amount = double.parse(_amountCtrl.text);
                    if (isEditing) {
                      final updated = widget.existingTx!.copyWith(
                        walletId: _selectedWalletId,
                        categoryId: _selectedCategoryId,
                        amount: amount,
                        type: _type,
                        merchant: _merchantCtrl.text.trim(),
                        note: _noteCtrl.text.trim(),
                      );
                      txVM.updateTransaction(
                        oldTx: widget.existingTx!,
                        updatedTx: updated,
                        walletViewModel: walletVM,
                      );
                    } else {
                      txVM.addTransaction(
                        walletId: _selectedWalletId!,
                        categoryId: _selectedCategoryId!,
                        amount: amount,
                        type: _type,
                        merchant: _merchantCtrl.text,
                        note: _noteCtrl.text,
                        occurredAt: DateTime.now(),
                        walletViewModel: walletVM,
                      );
                    }
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan Transaksi'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
