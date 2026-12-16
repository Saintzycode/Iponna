import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/transaction.dart';
import 'package:iponna/screens/categories/categories_screen.dart';
import 'package:iponna/state/ledger.dart';
import 'package:iponna/state/ledger_store.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryStore implements LedgerStore {
  _MemoryStore([this._state]);

  LedgerState? _state;

  @override
  LedgerState? load() => _state;

  @override
  Future<void> save(LedgerState state) async => _state = state;
}

Widget _app([LedgerState? initial]) => ProviderScope(
      overrides: [
        ledgerStoreProvider.overrideWithValue(_MemoryStore(initial)),
      ],
      child: const MaterialApp(home: CategoriesScreen()),
    );

void main() {
  testWidgets('an income category is added and deleted', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.text('Dining'), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('category-name')), 'Bonus');
    await tester.tap(find.byKey(const ValueKey('category-kind-income')));
    await tester.tap(find.byKey(const ValueKey('category-icon-gift')));
    await tester.pump();
    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();

    expect(find.text('Bonus'), findsOneWidget);

    final deleteButton = find.byTooltip('Delete category').last;
    await tester.ensureVisible(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Bonus'), findsNothing);
  });

  testWidgets('a category used by a transaction explains why it stays',
      (tester) async {
    final initial = LedgerState.empty(DateTime(2026, 12, 1)).copyWith(
      transactions: [
        Transaction(
          id: 'txn-1',
          title: 'Lunch',
          category: 'food',
          amount: -250,
          date: DateTime(2026, 12, 2),
        ),
      ],
    );
    await tester.pumpWidget(_app(initial));
    await tester.tap(find.byTooltip('Delete category').first);
    await tester.pumpAndSettle();

    expect(find.text('Category in use'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Dining'), findsOneWidget);
  });
}
