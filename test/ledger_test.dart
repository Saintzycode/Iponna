import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/account.dart';
import 'package:iponna/models/category.dart';
import 'package:iponna/state/ledger.dart';
import 'package:iponna/state/ledger_store.dart';

class _MemoryStore implements LedgerStore {
  LedgerState? _state;

  @override
  LedgerState? load() => _state;

  @override
  Future<void> save(LedgerState state) async => _state = state;
}

ProviderContainer _container(_MemoryStore store) => ProviderContainer.test(
      overrides: [ledgerStoreProvider.overrideWithValue(store)],
    );

void main() {
  test('adding an expense updates totals, category spend and balance', () {
    final container = _container(_MemoryStore());
    final before = container.read(ledgerProvider);

    container.read(ledgerProvider.notifier).addExpense(
          title: 'Lunch',
          category: 'food',
          amount: 250,
        );

    final after = container.read(ledgerProvider);
    expect(after.transactions.length, before.transactions.length + 1);
    expect(after.spentThisMonth, closeTo(before.spentThisMonth + 250, 0.001));
    expect(
      after.spentIn('food'),
      closeTo(before.spentIn('food') + 250, 0.001),
    );
    expect(after.balance, closeTo(before.balance - 250, 0.001));
  });

  test('adding income increases balance and income', () {
    final container = _container(_MemoryStore());
    final before = container.read(ledgerProvider);

    container.read(ledgerProvider.notifier).addIncome(
          title: 'Freelance',
          amount: 1500,
        );

    final after = container.read(ledgerProvider);
    expect(after.incomeThisMonth, closeTo(before.incomeThisMonth + 1500, 0.001));
    expect(after.balance, closeTo(before.balance + 1500, 0.001));
  });

  test('category spending sums to the monthly total', () {
    final ledger = _container(_MemoryStore()).read(ledgerProvider);
    final byCategory =
        ledger.spendingByCategory.values.fold(0.0, (sum, v) => sum + v);
    expect(byCategory, closeTo(ledger.spentThisMonth, 0.001));
  });

  test('the ledger persists across containers', () async {    final store = _MemoryStore();
    final first = _container(store);
    first.read(ledgerProvider.notifier).addExpense(
          title: 'Lunch',
          category: 'food',
          amount: 250,
        );
    await Future<void>.delayed(Duration.zero);

    final reloaded = _container(store).read(ledgerProvider);
    expect(reloaded.transactions.any((t) => t.title == 'Lunch'), isTrue);
    expect(
      reloaded.spentThisMonth,
      closeTo(first.read(ledgerProvider).spentThisMonth, 0.001),
    );
  });

  test('editing a category budget updates and persists it', () async {
    final store = _MemoryStore();
    final first = _container(store);
    first
        .read(ledgerProvider.notifier)
        .setCategoryBudget('fun', 4200);
    await Future<void>.delayed(Duration.zero);

    final reloaded = _container(store).read(ledgerProvider);
    expect(reloaded.categoryBudgets['fun'], 4200);
  });

  test('setting the monthly budget updates and persists it', () async {
    final store = _MemoryStore();
    final first = _container(store);
    first.read(ledgerProvider.notifier).setMonthlyBudget(25000);
    await Future<void>.delayed(Duration.zero);

    expect(_container(store).read(ledgerProvider).monthlyBudget, 25000);
  });

  test('a fresh ledger starts empty', () {
    final ledger = _container(_MemoryStore()).read(ledgerProvider);
    expect(ledger.transactions, isEmpty);
    expect(ledger.categoryBudgets, isEmpty);
    expect(ledger.goals, isEmpty);
    expect(ledger.monthlyBudget, 0);
    expect(ledger.savingsThisMonth, 0);
    expect(ledger.balance, 0);
    expect(ledger.accounts, isNotEmpty);
  });

  test('clearAll empties the ledger and persists it', () async {
    final store = _MemoryStore();
    final container = _container(store);
    final notifier = container.read(ledgerProvider.notifier);
    notifier.addExpense(
      title: 'Lunch',
      category: 'food',
      amount: 250,
    );
    notifier.setMonthlyBudget(25000);
    notifier.addGoal(name: 'Bike', target: 10000);
    expect(container.read(ledgerProvider).transactions.length, 1);

    notifier.clearAll();
    final cleared = container.read(ledgerProvider);
    expect(cleared.transactions, isEmpty);
    expect(cleared.goals, isEmpty);
    expect(cleared.monthlyBudget, 0);
    expect(cleared.balance, 0);

    await Future<void>.delayed(Duration.zero);
    expect(_container(store).read(ledgerProvider).transactions, isEmpty);
  });

  test('goals can be created and funded, and persist', () async {
    final store = _MemoryStore();
    final first = _container(store);
    first.read(ledgerProvider.notifier).addGoal(name: 'Bike', target: 10000);
    final goal = first
        .read(ledgerProvider)
        .goals
        .firstWhere((g) => g.name == 'Bike');
    first.read(ledgerProvider.notifier).contributeToGoal(goal.id, 1500);
    await Future<void>.delayed(Duration.zero);

    final saved = _container(store)
        .read(ledgerProvider)
        .goals
        .firstWhere((g) => g.name == 'Bike');
    expect(saved.saved, 1500);
    expect(saved.progress, closeTo(0.15, 0.001));
  });

  test('a funded goal is complete, and deleting it persists', () async {
    final store = _MemoryStore();
    final container = _container(store);
    final notifier = container.read(ledgerProvider.notifier);

    notifier.addGoal(name: 'Bike', target: 1000);
    final goal = container.read(ledgerProvider).goals.single;
    expect(goal.isComplete, isFalse);

    notifier.contributeToGoal(goal.id, 1000);
    expect(container.read(ledgerProvider).goals.single.isComplete, isTrue);

    notifier.deleteGoal(goal.id);
    expect(container.read(ledgerProvider).goals, isEmpty);

    await Future<void>.delayed(Duration.zero);
    expect(_container(store).read(ledgerProvider).goals, isEmpty);
  });

  test('expense and income categories are separate', () async {
    final container = _container(_MemoryStore());
    final ledger = container.read(ledgerProvider);
    expect(ledger.expenseCategories.map((c) => c.id), contains('food'));
    expect(ledger.incomeCategories.map((c) => c.id), contains('salary'));
    expect(
      ledger.expenseCategories.every((c) => c.kind == CategoryKind.expense),
      isTrue,
    );

    final notifier = container.read(ledgerProvider.notifier);
    notifier.addIncome(title: 'Pay', amount: 100);
    expect(container.read(ledgerProvider).transactions.single.category, 'salary');
    notifier.addIncome(title: 'Gift', amount: 50, categoryId: 'gift');
    expect(container.read(ledgerProvider).transactions.first.category, 'gift');
  });

  test('custom categories can be added, deleted, and backed up', () {
    final container = _container(_MemoryStore());
    final notifier = container.read(ledgerProvider.notifier);
    notifier.addCategory(
      label: 'Bonus',
      kind: CategoryKind.income,
      icon: 'gift',
    );
    final bonus = container.read(ledgerProvider).incomeCategories.last;
    expect(bonus.label, 'Bonus');
    expect(
      container.read(ledgerProvider).expenseCategories.any((c) => c.id == bonus.id),
      isFalse,
    );

    final backup = notifier.exportBackup();
    final other = _container(_MemoryStore());
    other.read(ledgerProvider.notifier).restoreBackup(backup);
    expect(
      other.read(ledgerProvider).incomeCategories.any((c) => c.label == 'Bonus'),
      isTrue,
    );

    expect(notifier.deleteCategory(bonus.id), isTrue);
    expect(
      container.read(ledgerProvider).incomeCategories.any((c) => c.id == bonus.id),
      isFalse,
    );
  });

  test('a category in use cannot be deleted', () {
    final container = _container(_MemoryStore());
    final notifier = container.read(ledgerProvider.notifier);
    notifier.addExpense(title: 'Lunch', category: 'food', amount: 250);

    expect(container.read(ledgerProvider).categoryRemoval('food'), CategoryRemoval.inUse);
    expect(notifier.deleteCategory('food'), isFalse);

    notifier.setCategoryBudget('fun', 1000);
    expect(container.read(ledgerProvider).categoryRemoval('fun'), CategoryRemoval.inUse);
  });

  test('the last category of a kind is kept', () {
    final container = _container(_MemoryStore());
    final notifier = container.read(ledgerProvider.notifier);
    for (final category
        in container.read(ledgerProvider).incomeCategories.skip(1).toList()) {
      expect(notifier.deleteCategory(category.id), isTrue);
    }
    final last = container.read(ledgerProvider).incomeCategories.single;
    expect(container.read(ledgerProvider).categoryRemoval(last.id), CategoryRemoval.lastOfKind);
    expect(notifier.deleteCategory(last.id), isFalse);
  });

  test('deleting a transaction returns its amount to the wallet', () async {
    final store = _MemoryStore();
    final container = _container(store);
    final notifier = container.read(ledgerProvider.notifier);

    notifier.addIncome(title: 'Pay', amount: 500, accountId: 'bank');
    final txn = container.read(ledgerProvider).transactions.single;
    expect(txn.accountId, 'bank');
    expect(container.read(ledgerProvider).accountById('bank').balance, 500);

    notifier.deleteTransaction(txn.id);
    final after = container.read(ledgerProvider);
    expect(after.transactions, isEmpty);
    expect(after.accountById('bank').balance, 0);

    await Future<void>.delayed(Duration.zero);
    expect(_container(store).read(ledgerProvider).transactions, isEmpty);
  });

  test('wallets keep their own balance and can be removed when empty',
      () async {
    final store = _MemoryStore();
    final container = _container(store);
    final notifier = container.read(ledgerProvider.notifier);

    notifier.addWallet(name: 'Maya', type: WalletType.ewallet);
    final maya = container.read(ledgerProvider).accounts.last;
    expect(maya.type, WalletType.ewallet);

    notifier.addIncome(title: 'Pay', amount: 500, accountId: maya.id);
    final funded = container.read(ledgerProvider);
    expect(funded.accountById(maya.id).balance, 500);
    expect(funded.accountById('cash').balance, 0);

    expect(notifier.removeWallet(maya.id), isFalse);
    notifier.transfer(fromId: maya.id, toId: 'cash', amount: 500);
    expect(notifier.removeWallet(maya.id), isTrue);
    expect(
      container.read(ledgerProvider).accounts.any((a) => a.id == maya.id),
      isFalse,
    );

    await Future<void>.delayed(Duration.zero);
    expect(
      _container(store).read(ledgerProvider).accounts.any((a) => a.id == maya.id),
      isFalse,
    );
  });

  test('transfer moves money between accounts and keeps the total', () async {
    final store = _MemoryStore();
    final first = _container(store);
    first.read(ledgerProvider.notifier).addIncome(
          title: 'Deposit',
          amount: 5000,
          accountId: 'gcash',
        );
    final before = first.read(ledgerProvider);

    first.read(ledgerProvider.notifier).transfer(
          fromId: 'gcash',
          toId: 'bank',
          amount: 1000,
        );

    final after = first.read(ledgerProvider);
    expect(
      after.accountById('gcash').balance,
      before.accountById('gcash').balance - 1000,
    );
    expect(
      after.accountById('bank').balance,
      before.accountById('bank').balance + 1000,
    );
    expect(after.balance, closeTo(before.balance, 0.001));

    await Future<void>.delayed(Duration.zero);
    expect(
      _container(store).read(ledgerProvider).accountById('gcash').balance,
      after.accountById('gcash').balance,
    );
  });

  test('a backup restores into a fresh ledger and persists', () async {
    final source = _container(_MemoryStore());
    source.read(ledgerProvider.notifier).addExpense(
          title: 'Backup lunch',
          category: 'food',
          amount: 333,
        );
    final backup = source.read(ledgerProvider.notifier).exportBackup();

    final store = _MemoryStore();
    final restored = _container(store);
    restored.read(ledgerProvider.notifier).restoreBackup(backup);
    expect(
      restored.read(ledgerProvider).transactions.any((t) => t.title == 'Backup lunch'),
      isTrue,
    );

    await Future<void>.delayed(Duration.zero);
    expect(
      _container(store).read(ledgerProvider).transactions.any((t) => t.title == 'Backup lunch'),
      isTrue,
    );
  });

  test('garbage is rejected as a backup', () {
    final container = _container(_MemoryStore());
    expect(
      () => container.read(ledgerProvider.notifier).restoreBackup('{"nope": true}'),
      throwsA(anything),
    );
  });
}
