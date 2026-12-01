# Kantong Pintar — Flutter MVVM Implementation

**Kantong Pintar** is a personal finance companion designed for university students (based on the AFL 1 Project Application Proposal by Jonathan Lumbanbatu / `0706012424031`). This Flutter application implements the **MVVM (Model-View-ViewModel)** architectural design pattern alongside the **Singleton** and **Repository** design patterns using the `provider` package.

---

## 1. Overview of the MVVM Pattern & Components

MVVM separates an application into three distinct layers to enforce loose coupling, maintainability, and testability:

- **Model (`lib/models` & `lib/repositories/`):** Represents the core domain entities and data operations (CRUD).
  - **Entities:** `UserModel`, `WalletModel`, `CategoryModel`, `TransactionModel`, `BudgetModel`, and `GoalModel`.
  - **Repositories:** `UserRepository`, `WalletRepository`, `CategoryRepository`, `TransactionRepository`, `BudgetRepository`, and `GoalRepository`. Each repository applies the **Singleton** pattern (`instance`) so every ViewModel accesses one consistent source of truth.
- **ViewModel (`lib/viewmodels`):** Classes extending `ChangeNotifier` (`AuthViewModel`, `WalletViewModel`, `CategoryViewModel`, `TransactionViewModel`, `BudgetViewModel`, `GoalViewModel`) that hold UI state, execute CRUD and business logic (such as **Safe-to-Spend Today** calculation, **70%/100% budget alerts**, and **smart merchant auto-categorization**), and call `notifyListeners()` whenever data changes.
- **View (`lib/views`):** Flutter UI screens (`LoginView`, `HomeShellView`, `DashboardView`, `TransactionsView`, `AddEditTransactionView`, `BudgetsView`, `WalletsView`, `GoalsView`, `InsightsView`) that remain focused on presentation and use `Consumer` widgets from `provider` to reactively rebuild when ViewModel state updates.

---

## 2. Reflection

Implementing Kantong Pintar with the MVVM design pattern gave me a much clearer understanding of how separation of concerns works in a real Flutter project. Previously, placing data lists, balance calculations, and widget trees inside stateful screens quickly made the code tangled and difficult to modify. By splitting the codebase into Models, Singleton Repositories, ChangeNotifier ViewModels, and Consumer-driven Views, each layer now has a single, focused responsibility. Updating a transaction automatically recalculates wallet balances, category budget progress, and the daily Safe-to-Spend figure without the UI needing to know how those formulas work.

The main challenge I faced was coordinating state updates across multiple ViewModels—specifically keeping `WalletViewModel`, `TransactionViewModel`, and `BudgetViewModel` synchronized whenever a user edits or deletes an expense. Designing clear CRUD methods and combining `MultiProvider` with `Consumer` widgets solved this cleanly. Overall, applying MVVM alongside the Singleton pattern showed me why established design patterns produce cleaner, more scalable, and easier-to-maintain Flutter applications.
