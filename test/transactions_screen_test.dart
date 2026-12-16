import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/account.dart';
import 'package:iponna/models/transaction.dart';
import 'package:iponna/screens/transactions/transactions_screen.dart';
import 'package:iponna/state/ledger.dart';
import 'package:iponna/state/ledger_store.dart';
import 'package:iponna/widgets/transaction_row.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryStore implements LedgerStore {
  _MemoryStore(this._state);

  LedgerState? _state;

  @override
  LedgerState? load() => _state;

  @override
  Future<void> save(LedgerState state) async => _state = state;
}

LedgerState _initial() => LedgerState.empty(DateTime(2026, 12, 1)).copyWith(
      accounts: const [
        Account(id: 'cash', name: 'Cash', balance: 1000),
        Account(id: 'bank', name: 'Bank', balance: 5000),
      ],
      transactions: [
        Transaction(
          id: 't1',
          title: 'Lunch',
          category: 'food',
          amount: -250,
          date: DateTime(2026, 12, 10),
          accountId: 'cash',
        ),
        Transaction(
          id: 't2',
          title: 'Salary',
          category: 'salary',
          amount: 5000,
          date: DateTime(2026, 12, 5),
          accountId: 'bank',
        ),
      ],
    );

Widget _app() => ProviderScope(
      overrides: [
        ledgerStoreProvider.overrideWithValue(_MemoryStore(_initial())),
      ],
      child: const MaterialApp(home: TransactionsScreen()),
    );

Finder _rowText(String text) => find.descendant(
      of: find.byType(TransactionRow),
      matching: find.text(text),
    );

void main() {
  testWidgets('lists entries, searches, and deletes one', (tester) async {
    await tester.pumpWidget(_app());
    expect(_rowText('Lunch'), findsOneWidget);
    expect(_rowText('Salary'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'salary');
    await tester.pump();
    expect(_rowText('Lunch'), findsNothing);
    expect(_rowText('Salary'), findsOneWidget);

    await tester.tap(_rowText('Salary'));
    await tester.pumpAndSettle();
    expect(find.text('Transaction'), findsOneWidget);

    await tester.tap(find.text('Delete transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(_rowText('Salary'), findsNothing);
  });

  testWidgets('an empty history explains what to do', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ledgerStoreProvider.overrideWithValue(
            _MemoryStore(LedgerState.empty(DateTime(2026, 12, 1))),
          ),
        ],
        child: const MaterialApp(home: TransactionsScreen()),
      ),
    );
    expect(find.text('No transactions yet'), findsOneWidget);
  });
}
