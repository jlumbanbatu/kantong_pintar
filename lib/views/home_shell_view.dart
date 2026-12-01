import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'add_edit_transaction_view.dart';
import 'budgets_view.dart';
import 'dashboard_view.dart';
import 'goals_view.dart';
import 'insights_view.dart';
import 'transactions_view.dart';
import 'wallets_view.dart';

class HomeShellView extends StatefulWidget {
  const HomeShellView({super.key});

  @override
  State<HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<HomeShellView> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardView(),
    TransactionsView(),
    BudgetsView(),
    WalletsView(),
    GoalsView(),
  ];

  final List<String> _titles = const [
    'Kantong Pintar',
    'Transaksi',
    'Budget Bulanan',
    'Dompet',
    'Target Tabungan',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            tooltip: 'Ringkasan & Grafik (US-07)',
            icon: const Icon(Icons.pie_chart_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InsightsView()),
              );
            },
          ),
          Consumer<AuthViewModel>(
            builder: (context, authVM, _) {
              return IconButton(
                tooltip: 'Keluar',
                icon: const Icon(Icons.logout),
                onPressed: authVM.logout,
              );
            },
          ),
        ],
      ),
      body: _pages[_currentIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTransactionView()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Catat Cepat'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_outlined),
            selectedIcon: Icon(Icons.account_balance),
            label: 'Budget',
          ),
          NavigationDestination(
            icon: Icon(Icons.wallet_outlined),
            selectedIcon: Icon(Icons.wallet),
            label: 'Dompet',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Target',
          ),
        ],
      ),
    );
  }
}
