import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/budget_viewmodel.dart';
import 'viewmodels/category_viewmodel.dart';
import 'viewmodels/goal_viewmodel.dart';
import 'viewmodels/transaction_viewmodel.dart';
import 'viewmodels/wallet_viewmodel.dart';
import 'views/home_shell_view.dart';
import 'views/login_view.dart';

void main() {
  runApp(const KantongPintarApp());
}

class KantongPintarApp extends StatelessWidget {
  const KantongPintarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => WalletViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()),
        ChangeNotifierProvider(create: (_) => TransactionViewModel()),
        ChangeNotifierProvider(create: (_) => BudgetViewModel()),
        ChangeNotifierProvider(create: (_) => GoalViewModel()),
      ],
      child: MaterialApp(
        title: 'Kantong Pintar',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: Consumer<AuthViewModel>(
          builder: (context, authVM, _) {
            return authVM.isAuthenticated
                ? const HomeShellView()
                : const LoginView();
          },
        ),
      ),
    );
  }
}
