import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';
import 'ledger_store.dart';

/// Overridden in `main` with the platform-backed store.
final ledgerStoreProvider = Provider<LedgerStore>(
  (ref) => throw UnimplementedError('ledgerStoreProvider must be overridden'),
);

final ledgerProvider = NotifierProvider<Ledger, LedgerState>(Ledger.new);

/// Single source of truth for balances, spending and budgets.
class Ledger extends Notifier<LedgerState> {
  @override
  LedgerState build() {
    final now = DateTime.now();
    final loaded = ref.read(ledgerStoreProvider).load();
    if (loaded == null) return LedgerState.empty(now);
    return loaded.copyWith(period: DateTime(now.year, now.month, 1));
  }

  void addExpense({
    required String title,
    required String category,
    required double amount,
    DateTime? date,
    String? accountId,
  }) {
    final value = amount.abs();
    final walletId = accountId ?? state.accounts.first.id;
    _add(
      Transaction(
        id: _nextId(),
        title: title,
        category: category,
        amount: -value,
        date: date ?? DateTime.now(),
        accountId: walletId,
      ),
      accountId: walletId,
      delta: -value,
    );
  }

  void addIncome({
    required String title,
    required double amount,
    String? categoryId,
    DateTime? date,
    String? accountId,
  }) {
    final value = amount.abs();
    final walletId = accountId ?? state.accounts.first.id;
    _add(
      Transaction(
        id: _nextId(),
        title: title,
        category: categoryId ?? state.incomeCategories.first.id,
        amount: value,
        date: date ?? DateTime.now(),
        accountId: walletId,
      ),
      accountId: walletId,
      delta: value,
    );
  }

  void transfer({
    required String fromId,
    required String toId,
    required double amount,
  }) {
    if (amount <= 0 || fromId == toId) return;
    if (amount > state.accountById(fromId).balance) return;
    final accounts = [
      for (final account in state.accounts)
        if (account.id == fromId)
          account.copyWith(balance: account.balance - amount)
        else if (account.id == toId)
          account.copyWith(balance: account.balance + amount)
        else
          account,
    ];
    _commit(state.copyWith(accounts: accounts));
  }

  /// Adds a wallet with an empty balance.
  void addWallet({required String name, required WalletType type}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final wallet = Account(
      id: 'wallet-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      balance: 0,
      type: type,
    );
    _commit(state.copyWith(accounts: [...state.accounts, wallet]));
  }

  /// Removes an empty wallet. Returns false when it still holds money or is
  /// the last wallet.
  bool removeWallet(String id) {
    final matches = state.accounts.where((account) => account.id == id);
    if (matches.isEmpty) return false;
    if (matches.first.balance != 0 || state.accounts.length <= 1) return false;
    _commit(
      state.copyWith(
        accounts: [
          for (final account in state.accounts)
            if (account.id != id) account,
        ],
      ),
    );
    return true;
  }

  /// Removes an entry and puts its amount back on the wallet it came from.
  void deleteTransaction(String id) {
    final matches = state.transactions.where((t) => t.id == id);
    if (matches.isEmpty) return;
    final txn = matches.first;
    final accounts = txn.accountId == null
        ? state.accounts
        : [
            for (final account in state.accounts)
              account.id == txn.accountId
                  ? account.copyWith(balance: account.balance - txn.amount)
                  : account,
          ];
    _commit(
      state.copyWith(
        transactions: [
          for (final t in state.transactions)
            if (t.id != id) t,
        ],
        accounts: accounts,
      ),
    );
  }

  void saveForLater(double amount) {
    _commit(state.copyWith(savingsThisMonth: state.savingsThisMonth + amount));
  }

  void setCategoryBudget(String category, double limit) {
    final next = Map<String, double>.from(state.categoryBudgets);
    if (limit <= 0) {
      next.remove(category);
    } else {
      next[category] = limit;
    }
    _commit(state.copyWith(categoryBudgets: next));
  }

  /// Adds a custom category to the expense or income side.
  void addCategory({
    required String label,
    required CategoryKind kind,
    required String icon,
  }) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;
    final category = LedgerCategory(
      id: 'cat-${DateTime.now().microsecondsSinceEpoch}',
      label: trimmed,
      kind: kind,
      icon: icon,
    );
    _commit(state.copyWith(categories: [...state.categories, category]));
  }

  /// Deletes a category only when nothing uses it and its side keeps one.
  bool deleteCategory(String id) {
    if (state.categoryRemoval(id) != CategoryRemoval.allowed) return false;
    _commit(
      state.copyWith(
        categories: [
          for (final c in state.categories)
            if (c.id != id) c,
        ],
      ),
    );
    return true;
  }

  void setMonthlyBudget(double amount) {
    if (amount <= 0) return;
    _commit(state.copyWith(monthlyBudget: amount));
  }

  void addGoal({required String name, required double target}) {
    if (name.trim().isEmpty || target <= 0) return;
    final goal = SavingsGoal(
      id: 'goal-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      target: target,
      saved: 0,
    );
    _commit(state.copyWith(goals: [...state.goals, goal]));
  }

  void deleteGoal(String goalId) {
    _commit(
      state.copyWith(
        goals: [
          for (final goal in state.goals)
            if (goal.id != goalId) goal,
        ],
      ),
    );
  }

  void contributeToGoal(String goalId, double amount) {
    if (amount <= 0) return;
    final goals = [
      for (final goal in state.goals)
        goal.id == goalId ? goal.copyWith(saved: goal.saved + amount) : goal,
    ];
    _commit(
      state.copyWith(
        goals: goals,
        savingsThisMonth: state.savingsThisMonth + amount,
      ),
    );
  }

  void clearAll() {
    _commit(LedgerState.empty(DateTime.now()));
  }

  /// The whole ledger as a portable JSON document.
  String exportBackup() => jsonEncode({
        'app': 'iponna',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'ledger': state.toJson(),
      });

  /// Replaces the ledger with the contents of [exportBackup] output.
  ///
  /// Throws when [contents] is not a readable Iponna backup.
  void restoreBackup(String contents) {
    final decoded = jsonDecode(contents);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Not an Iponna backup');
    }
    final ledger = decoded['ledger'];
    final map = ledger is Map<String, dynamic> ? ledger : decoded;
    _commit(LedgerState.fromJson(map));
  }

  void _add(
    Transaction transaction, {
    String? accountId,
    required double delta,
  }) {
    final id = accountId ?? state.accounts.first.id;
    final accounts = [
      for (final account in state.accounts)
        account.id == id
            ? account.copyWith(balance: account.balance + delta)
            : account,
    ];
    _commit(
      state.copyWith(
        transactions: [transaction, ...state.transactions],
        accounts: accounts,
      ),
    );
  }

  void _commit(LedgerState next) {
    state = next;
    unawaited(ref.read(ledgerStoreProvider).save(next));
  }

  String _nextId() => 'txn-${DateTime.now().microsecondsSinceEpoch}';
}

enum CategoryRemoval { allowed, inUse, lastOfKind }

class LedgerState {
  LedgerState({
    required this.transactions,
    required this.categoryBudgets,
    required this.monthlyBudget,
    required this.savingsThisMonth,
    required this.accounts,
    required this.period,
    required this.goals,
    required this.categories,
  });

  /// A fresh ledger: no activity, no budgets, zero balances.
  factory LedgerState.empty(DateTime now) => LedgerState(
        transactions: const [],
        categoryBudgets: const {},
        monthlyBudget: 0,
        savingsThisMonth: 0,
        accounts: const [
          Account(
            id: 'gcash',
            name: 'GCash',
            balance: 0,
            type: WalletType.ewallet,
          ),
          Account(id: 'bank', name: 'Bank', balance: 0, type: WalletType.bank),
          Account(id: 'cash', name: 'Cash', balance: 0, type: WalletType.cash),
        ],
        period: DateTime(now.year, now.month, 1),
        goals: const [],
        categories: LedgerCategory.defaults,
      );

  final List<Transaction> transactions;
  final Map<String, double> categoryBudgets;
  final List<LedgerCategory> categories;
  final double monthlyBudget;
  final double savingsThisMonth;
  final List<Account> accounts;

  /// First day of the month the totals refer to.
  final DateTime period;

  final List<SavingsGoal> goals;

  double get balance =>
      accounts.fold(0.0, (sum, account) => sum + account.balance);

  Account accountById(String id) => accounts.firstWhere(
        (account) => account.id == id,
        orElse: () => accounts.first,
      );

  double get incomeThisMonth =>
      transactions.where((t) => !t.isExpense).fold(0.0, (sum, t) => sum + t.amount);

  double get spentThisMonth => _inPeriod(transactions)
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount.abs());

  double spentIn(String category) => _inPeriod(transactions)
      .where((t) => t.isExpense && t.category == category)
      .fold(0.0, (sum, t) => sum + t.amount.abs());

  LedgerCategory? categoryOrNull(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  LedgerCategory categoryById(String id) =>
      categoryOrNull(id) ?? LedgerCategory.fallback;

  /// Whether [id] can be deleted, and why not when it can't.
  CategoryRemoval categoryRemoval(String id) {
    final category = categoryOrNull(id);
    if (category == null) return CategoryRemoval.lastOfKind;
    if (transactions.any((t) => t.category == id) ||
        categoryBudgets.containsKey(id)) {
      return CategoryRemoval.inUse;
    }
    if (categories.where((c) => c.kind == category.kind).length <= 1) {
      return CategoryRemoval.lastOfKind;
    }
    return CategoryRemoval.allowed;
  }

  List<LedgerCategory> get expenseCategories => [
        for (final category in categories)
          if (category.kind == CategoryKind.expense) category,
      ];

  List<LedgerCategory> get incomeCategories => [
        for (final category in categories)
          if (category.kind == CategoryKind.income) category,
      ];

  double get budgetUsed =>
      monthlyBudget == 0 ? 0 : (spentThisMonth / monthlyBudget).clamp(0.0, 1.0);

  double get remainingBudget => monthlyBudget - spentThisMonth;

  String? get topCategory {
    final entries = spendingByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.isEmpty ? null : entries.first.key;
  }

  /// Categories with spending, largest first.
  Map<String, double> get spendingByCategory {
    final spent = {
      for (final category in expenseCategories) category.id: spentIn(category.id),
    }..removeWhere((_, value) => value <= 0);
    final sorted = spent.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  List<Transaction> get sortedByDate =>
      [...transactions]..sort((a, b) => b.date.compareTo(a.date));

  Iterable<Transaction> _inPeriod(List<Transaction> items) => items.where(
        (t) => t.date.year == period.year && t.date.month == period.month,
      );

  LedgerState copyWith({
    List<Transaction>? transactions,
    Map<String, double>? categoryBudgets,
    double? monthlyBudget,
    double? savingsThisMonth,
    DateTime? period,
    List<SavingsGoal>? goals,
    List<Account>? accounts,
    List<LedgerCategory>? categories,
  }) {
    return LedgerState(
      transactions: transactions ?? this.transactions,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      savingsThisMonth: savingsThisMonth ?? this.savingsThisMonth,
      accounts: accounts ?? this.accounts,
      period: period ?? this.period,
      goals: goals ?? this.goals,
      categories: categories ?? this.categories,
    );
  }

  factory LedgerState.fromJson(Map<String, dynamic> json) {
    final categories = [
      for (final item in json['categories'] as List<dynamic>? ?? [])
        LedgerCategory.fromJson(item as Map<String, dynamic>),
    ];
    // Category ids are stable strings, so pre-category saves load unchanged.
    final budgets = (json['categoryBudgets'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );
    final transactions = (json['transactions'] as List<dynamic>)
        .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
        .toList();
    final storedAccounts = json['accounts'] as List<dynamic>?;
    final accounts = storedAccounts != null
        ? storedAccounts
            .map((item) => Account.fromJson(item as Map<String, dynamic>))
            .toList()
        // Older saves kept one starting balance; fold the ledger into one account.
        : [
            Account(
              id: 'cash',
              name: 'Cash',
              balance: (json['startingBalance'] as num).toDouble() +
                  transactions.fold(0.0, (sum, t) => sum + t.amount),
            ),
          ];
    return LedgerState(
      transactions: transactions,
      categoryBudgets: budgets,
      monthlyBudget: (json['monthlyBudget'] as num).toDouble(),
      savingsThisMonth: (json['savingsThisMonth'] as num).toDouble(),
      accounts: accounts,
      period: DateTime.parse(json['period'] as String),
      goals: (json['goals'] as List<dynamic>? ?? [])
          .map((item) => SavingsGoal.fromJson(item as Map<String, dynamic>))
          .toList(),
      categories:
          categories.isEmpty ? LedgerCategory.defaults : categories,
    );
  }

  Map<String, dynamic> toJson() => {
        'transactions': [for (final t in transactions) t.toJson()],
        'categoryBudgets': {
          for (final entry in categoryBudgets.entries)
            entry.key: entry.value,
        },
        'categories': [for (final category in categories) category.toJson()],
        'monthlyBudget': monthlyBudget,
        'savingsThisMonth': savingsThisMonth,
        'accounts': [for (final account in accounts) account.toJson()],
        'period': period.toIso8601String(),
        'goals': [for (final goal in goals) goal.toJson()],
      };
}
