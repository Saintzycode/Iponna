import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/money.dart';
import '../models/alert.dart';
import 'backup.dart';
import 'ledger.dart';

/// Alerts derived from the ledger, newest state first. No stored read state:
/// the list always reflects what is true right now.
final alertsProvider = Provider<List<LedgerAlert>>((ref) {
  return buildAlerts(
    ledger: ref.watch(ledgerProvider),
    lastBackup: ref.watch(lastBackupProvider),
    now: DateTime.now(),
  );
});

/// Alerts that have not been posted to the OS yet.
List<LedgerAlert> freshAlerts(List<LedgerAlert> alerts, Set<String> shown) => [
      for (final alert in alerts)
        if (!shown.contains(alert.id)) alert,
    ];

List<LedgerAlert> buildAlerts({
  required LedgerState ledger,
  required DateTime? lastBackup,
  required DateTime now,
}) {
  final alerts = <LedgerAlert>[];

  if (ledger.monthlyBudget > 0) {
    final used = ledger.spentThisMonth / ledger.monthlyBudget;
    if (used >= 1) {
      alerts.add(
        LedgerAlert(
          id: 'budget-over',
          kind: AlertKind.budgetOver,
          title: 'Over your monthly budget',
          body:
              'You spent ${formatPeso(ledger.spentThisMonth)} of '
              '${formatPeso(ledger.monthlyBudget)} this month.',
        ),
      );
    } else if (used >= 0.8) {
      alerts.add(
        LedgerAlert(
          id: 'budget-near',
          kind: AlertKind.budgetNear,
          title: 'Monthly budget almost used',
          body:
              '${(used * 100).round()}% used · '
              '${formatPeso(ledger.remainingBudget)} left.',
        ),
      );
    }
  }

  for (final entry in ledger.categoryBudgets.entries) {
    final limit = entry.value;
    if (limit <= 0) continue;
    final spent = ledger.spentIn(entry.key);
    final used = spent / limit;
    final label = ledger.categoryById(entry.key).label;
    if (used >= 1) {
      alerts.add(
        LedgerAlert(
          id: 'category-over-${entry.key}',
          kind: AlertKind.categoryOver,
          title: '$label is over budget',
          body: '${formatPeso(spent)} of ${formatPeso(limit)} spent.',
        ),
      );
    } else if (used >= 0.8) {
      alerts.add(
        LedgerAlert(
          id: 'category-near-${entry.key}',
          kind: AlertKind.categoryNear,
          title: '$label budget is tight',
          body:
              '${(used * 100).round()}% used · '
              '${formatPeso(limit - spent)} left.',
        ),
      );
    }
  }

  for (final goal in ledger.goals) {
    if (goal.isComplete) {
      alerts.add(
        LedgerAlert(
          id: 'goal-reached-${goal.id}',
          kind: AlertKind.goalReached,
          title: 'Goal reached: ${goal.name}',
          body:
              'You saved ${formatPeso(goal.saved)} of '
              '${formatPeso(goal.target)}.',
        ),
      );
    } else if (goal.progress >= 0.8) {
      alerts.add(
        LedgerAlert(
          id: 'goal-near-${goal.id}',
          kind: AlertKind.goalNear,
          title: 'Almost there: ${goal.name}',
          body: '${formatPeso(goal.target - goal.saved)} to go.',
        ),
      );
    }
  }

  // Nothing to lose yet, so no backup nagging on a brand-new ledger.
  final hasSomethingToLose =
      ledger.transactions.isNotEmpty || ledger.goals.isNotEmpty;
  if (hasSomethingToLose) {
    final days = lastBackup == null
        ? null
        : DateTime(now.year, now.month, now.day)
            .difference(
              DateTime(lastBackup.year, lastBackup.month, lastBackup.day),
            )
            .inDays;
    if (days == null) {
      alerts.add(
        const LedgerAlert(
          id: 'backup',
          kind: AlertKind.backup,
          title: 'Back up your ledger',
          body:
              'Your data lives only on this device. Export a backup from '
              'Settings so you can restore it later.',
        ),
      );
    } else if (days >= 30) {
      alerts.add(
        LedgerAlert(
          id: 'backup',
          kind: AlertKind.backup,
          title: 'Back up your ledger',
          body: 'Your last backup was $days days ago.',
        ),
      );
    }
  }

  alerts.sort((a, b) => a.kind.index.compareTo(b.kind.index));
  return alerts;
}
