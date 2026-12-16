import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/alert.dart';
import 'package:iponna/models/savings_goal.dart';
import 'package:iponna/models/transaction.dart';
import 'package:iponna/state/ledger.dart';
import 'package:iponna/state/notifications.dart';

final _now = DateTime(2026, 12, 15);

LedgerState _ledger({
  double monthlyBudget = 0,
  Map<String, double> budgets = const {},
  List<Transaction> transactions = const [],
  List<SavingsGoal> goals = const [],
}) =>
    LedgerState.empty(_now).copyWith(
      monthlyBudget: monthlyBudget,
      categoryBudgets: budgets,
      transactions: transactions,
      goals: goals,
    );

Transaction _expense(String title, String category, double amount) =>
    Transaction(
      id: 'txn-$title',
      title: title,
      category: category,
      amount: -amount,
      date: DateTime(2026, 12, 2),
    );

void main() {
  test('a brand-new ledger has no alerts', () {
    expect(
      buildAlerts(ledger: LedgerState.empty(_now), lastBackup: null, now: _now),
      isEmpty,
    );
  });

  test('an over-budget month comes first, with a backup reminder after it', () {
    final alerts = buildAlerts(
      ledger: _ledger(
        monthlyBudget: 1000,
        transactions: [_expense('Rent', 'bills', 1200)],
      ),
      lastBackup: null,
      now: _now,
    );
    expect(alerts.first.kind, AlertKind.budgetOver);
    expect(alerts.map((a) => a.kind), contains(AlertKind.backup));
  });

  test('crossing 80% warns but does not mark the budget as over', () {
    final alerts = buildAlerts(
      ledger: _ledger(
        monthlyBudget: 1000,
        transactions: [_expense('Food', 'food', 850)],
      ),
      lastBackup: DateTime(2026, 12, 14),
      now: _now,
    );
    expect(alerts.single.kind, AlertKind.budgetNear);
  });

  test('category limits and completed goals are flagged', () {
    final alerts = buildAlerts(
      ledger: _ledger(
        budgets: const {'food': 100},
        transactions: [_expense('Lunch', 'food', 120)],
        goals: const [
          SavingsGoal(id: 'g1', name: 'Bike', target: 1000, saved: 1000),
        ],
      ),
      lastBackup: DateTime(2026, 12, 14),
      now: _now,
    );
    expect(alerts.map((a) => a.kind), [
      AlertKind.categoryOver,
      AlertKind.goalReached,
    ]);
  });

  test('a backup reminder appears only when data is older than 30 days', () {
    final ledger = _ledger(
      transactions: [_expense('Coffee', 'food', 50)],
    );
    expect(
      buildAlerts(
        ledger: ledger,
        lastBackup: DateTime(2026, 12, 14),
        now: _now,
      ),
      isEmpty,
    );
    final stale = buildAlerts(
      ledger: ledger,
      lastBackup: DateTime(2026, 11, 1),
      now: _now,
    );
    expect(stale.single.kind, AlertKind.backup);
    expect(stale.single.body, contains('44 days ago'));
  });

  test('freshAlerts drops the alerts already posted', () {
    const a = LedgerAlert(id: 'a', kind: AlertKind.backup, title: '', body: '');
    const b = LedgerAlert(
      id: 'b',
      kind: AlertKind.budgetOver,
      title: '',
      body: '',
    );
    expect(freshAlerts([a, b], {'a'}), [b]);
  });
}
