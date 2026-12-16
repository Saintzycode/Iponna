import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/account.dart';
import 'package:iponna/models/savings_goal.dart';
import 'package:iponna/models/transaction.dart';
import 'package:iponna/state/app_database.dart';
import 'package:iponna/state/drift_ledger_store.dart';
import 'package:iponna/state/ledger.dart';
import 'package:shared_preferences/shared_preferences.dart';

LedgerState _sample(DateTime now) => LedgerState.empty(now).copyWith(
      transactions: [
        Transaction(
          id: 'txn-1',
          title: 'Lunch',
          category: 'food',
          amount: -250,
          date: now,
          accountId: 'cash',
        ),
        Transaction(
          id: 'txn-2',
          title: 'Salary',
          category: 'other',
          amount: 5000,
          date: now,
        ),
      ],
      categoryBudgets: const {
        'food': 1000,
        'groceries': 500,
      },
      monthlyBudget: 20000,
      savingsThisMonth: 750,
      accounts: const [
        Account(
          id: 'cash',
          name: 'Cash',
          balance: 4750,
          type: WalletType.ewallet,
        ),
        Account(id: 'bank', name: 'Bank', balance: 12000, type: WalletType.bank),
      ],
      goals: const [
        SavingsGoal(id: 'goal-1', name: 'Bike', target: 10000, saved: 1500),
      ],
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('round-trips the full ledger through SQLite', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = await DriftLedgerStore.open(prefs, database: db);
    final state = _sample(DateTime(2026, 12, 1));
    await store.save(state);

    final reopened = await DriftLedgerStore.open(prefs, database: db);
    final loaded = reopened.load()!;

    expect(loaded.monthlyBudget, state.monthlyBudget);
    expect(loaded.savingsThisMonth, state.savingsThisMonth);
    expect(loaded.period, state.period);
    expect(loaded.transactions.length, state.transactions.length);
    expect(loaded.transactions.first.title, state.transactions.first.title);
    expect(loaded.transactions.first.accountId, 'cash');
    expect(loaded.accounts.map((a) => a.id), state.accounts.map((a) => a.id));
    expect(loaded.accounts.first.balance, state.accounts.first.balance);
    expect(loaded.accounts.first.type, WalletType.ewallet);
    expect(loaded.goals.length, state.goals.length);
    expect(
      loaded.categoryBudgets['groceries'],
      state.categoryBudgets['groceries'],
    );
  });

  test('imports the legacy shared-preferences JSON once', () async {
    final state = _sample(DateTime(2026, 12, 1));
    SharedPreferences.setMockInitialValues({
      legacyLedgerPrefsKey: jsonEncode(state.toJson()),
    });
    final prefs = await SharedPreferences.getInstance();

    final store = await DriftLedgerStore.open(prefs, database: db);
    expect(store.load()!.transactions.length, state.transactions.length);
    expect(prefs.getString(legacyLedgerPrefsKey), isNull);

    // Imported rows are now in the database, not just the cache.
    final reopened = await DriftLedgerStore.open(prefs, database: db);
    expect(reopened.load()!.transactions.length, state.transactions.length);
  });

  test('a later save replaces the previous snapshot', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = await DriftLedgerStore.open(prefs, database: db);
    final state = _sample(DateTime(2026, 12, 1));
    await store.save(state);
    await store.save(
      state.copyWith(monthlyBudget: 35000, savingsThisMonth: 900),
    );

    final reopened = await DriftLedgerStore.open(prefs, database: db);
    expect(reopened.load()!.monthlyBudget, 35000);
    expect(reopened.load()!.savingsThisMonth, 900);
    final rows = await db.select(db.ledgerMetas).get();
    expect(rows.length, 1);
  });
}
