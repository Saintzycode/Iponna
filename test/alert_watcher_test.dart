import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/alert.dart';
import 'package:iponna/models/transaction.dart';
import 'package:iponna/state/alert_notifier.dart';
import 'package:iponna/state/ledger.dart';
import 'package:iponna/state/ledger_store.dart';
import 'package:iponna/state/prefs.dart';
import 'package:iponna/widgets/alert_watcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements LedgerStore {
  _MemoryStore(this._state);

  LedgerState? _state;

  @override
  LedgerState? load() => _state;

  @override
  Future<void> save(LedgerState state) async => _state = state;
}

class _FakeNotifier implements AlertNotifier {
  final shown = <String>[];

  @override
  Future<void> show(LedgerAlert alert) async => shown.add(alert.id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('each alert is posted once across launches', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ledger = LedgerState.empty(DateTime(2026, 12, 1)).copyWith(
      monthlyBudget: 1000,
      transactions: [
        Transaction(
          id: 'txn-1',
          title: 'Rent',
          category: 'bills',
          amount: -1200,
          date: DateTime(2026, 12, 2),
        ),
      ],
    );
    final notifier = _FakeNotifier();

    Widget tree() => ProviderScope(
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            ledgerStoreProvider.overrideWithValue(_MemoryStore(ledger)),
            alertNotifierProvider.overrideWithValue(notifier),
          ],
          child: const MaterialApp(home: AlertWatcher(child: SizedBox())),
        );

    await tester.pumpWidget(tree());
    await tester.pumpAndSettle();
    expect(notifier.shown, ['budget-over', 'backup']);

    // A new launch with the same alerts does not post them again.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(tree());
    await tester.pumpAndSettle();
    expect(notifier.shown, ['budget-over', 'backup']);
  });
}
