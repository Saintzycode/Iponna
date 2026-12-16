import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';
import 'app_database.dart';
import 'ledger.dart';
import 'ledger_store.dart';

/// JSON blob written by older builds before the ledger moved to SQLite.
const legacyLedgerPrefsKey = 'iponna.ledger.v1';

/// SQLite-backed ledger store. Keeps the current snapshot in memory so the
/// synchronous [load] contract stays intact, and writes every change through.
class DriftLedgerStore implements LedgerStore {
  DriftLedgerStore._(this._db, this._cached);

  final AppDatabase _db;
  LedgerState? _cached;
  Future<void> _pending = Future.value();

  static Future<DriftLedgerStore> open(
    SharedPreferences prefs, {
    AppDatabase? database,
  }) async {
    final db = database ?? AppDatabase();
    LedgerState? cached;
    try {
      cached = await _load(db);
    } catch (_) {
      // Unreadable database falls back to an empty ledger.
    }
    if (cached == null) {
      final legacy = prefs.getString(legacyLedgerPrefsKey);
      if (legacy != null) {
        try {
          cached = LedgerState.fromJson(jsonDecode(legacy) as Map<String, dynamic>);
          await _replace(db, cached);
          await prefs.remove(legacyLedgerPrefsKey);
        } catch (_) {
          // Leave unreadable legacy data untouched; the ledger starts empty.
          cached = null;
        }
      }
    }
    return DriftLedgerStore._(db, cached);
  }

  @override
  LedgerState? load() => _cached;

  @override
  Future<void> save(LedgerState state) {
    _cached = state;
    // Serialize writes so rapid edits land in order.
    final next = _pending.then((_) => _replace(_db, state));
    _pending = next.then<void>((_) {}, onError: (_) {});
    return next;
  }

  Future<void> close() => _db.close();

  static Future<LedgerState?> _load(AppDatabase db) async {
    final meta = await (db.select(db.ledgerMetas)
          ..where((row) => row.id.equals(1)))
        .getSingleOrNull();
    if (meta == null) return null;

    final accounts = await (db.select(db.accounts)
          ..orderBy([(row) => OrderingTerm(expression: row.position)]))
        .get();
    if (accounts.isEmpty) return null;
    final transactions = await (db.select(db.transactions)
          ..orderBy([(row) => OrderingTerm(expression: row.position)]))
        .get();
    final goals = await (db.select(db.savingsGoals)
          ..orderBy([(row) => OrderingTerm(expression: row.position)]))
        .get();
    final budgets = await db.select(db.categoryBudgets).get();
    final categoryRows = await (db.select(db.categories)
          ..orderBy([(row) => OrderingTerm(expression: row.position)]))
        .get();
    final categoryList = [
      for (final row in categoryRows)
        LedgerCategory(
          id: row.id,
          label: row.label,
          kind: CategoryKind.values.asNameMap()[row.kind] ??
              CategoryKind.expense,
          icon: row.icon,
        ),
    ];

    return LedgerState(
      transactions: [
        for (final row in transactions)
          Transaction(
            id: row.id,
            title: row.title,
            category: row.category,
            amount: row.amount,
            date: row.date,
            accountId: row.accountId,
          ),
      ],
      categoryBudgets: {
        for (final row in budgets) row.category: row.limitAmount,
      },
      monthlyBudget: meta.monthlyBudget,
      savingsThisMonth: meta.savingsThisMonth,
      accounts: [
        for (final row in accounts)
          Account(
            id: row.id,
            name: row.name,
            balance: row.balance,
            type: WalletType.values.asNameMap()[row.type] ?? WalletType.cash,
          ),
      ],
      period: meta.period,
      goals: [
        for (final row in goals)
          SavingsGoal(
            id: row.id,
            name: row.name,
            target: row.target,
            saved: row.saved,
          ),
      ],
      categories:
          categoryList.isEmpty ? LedgerCategory.defaults : categoryList,
    );
  }

  static Future<void> _replace(AppDatabase db, LedgerState state) {
    return db.transaction(() async {
      for (final table in [
        db.transactions,
        db.accounts,
        db.savingsGoals,
        db.categoryBudgets,
        db.categories,
        db.ledgerMetas,
      ]) {
        await db.delete(table as TableInfo<Table, dynamic>).go();
      }
      await db.batch((batch) {
        batch.insertAll(db.accounts, [
          for (final (index, account) in state.accounts.indexed)
            AccountsCompanion.insert(
              id: account.id,
              name: account.name,
              balance: account.balance,
              type: Value(account.type.name),
              position: index,
            ),
        ]);
        batch.insertAll(db.transactions, [
          for (final (index, txn) in state.transactions.indexed)
            TransactionsCompanion.insert(
              id: txn.id,
              title: txn.title,
              category: txn.category,
              amount: txn.amount,
              date: txn.date,
              accountId: Value(txn.accountId),
              position: index,
            ),
        ]);
        batch.insertAll(db.savingsGoals, [
          for (final (index, goal) in state.goals.indexed)
            SavingsGoalsCompanion.insert(
              id: goal.id,
              name: goal.name,
              target: goal.target,
              saved: goal.saved,
              position: index,
            ),
        ]);
        batch.insertAll(db.categoryBudgets, [
          for (final entry in state.categoryBudgets.entries)
            CategoryBudgetsCompanion.insert(
              category: entry.key,
              limitAmount: entry.value,
            ),
        ]);
        batch.insertAll(db.categories, [
          for (final (index, category) in state.categories.indexed)
            CategoriesCompanion.insert(
              id: category.id,
              label: category.label,
              kind: category.kind.name,
              icon: category.icon,
              position: index,
            ),
        ]);
        batch.insert(
          db.ledgerMetas,
          LedgerMetasCompanion.insert(
            id: const Value(1),
            monthlyBudget: state.monthlyBudget,
            savingsThisMonth: state.savingsThisMonth,
            period: state.period,
          ),
        );
      });
    });
  }
}
