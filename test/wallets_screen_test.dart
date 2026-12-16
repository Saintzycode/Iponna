import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/account.dart';
import 'package:iponna/screens/wallets/wallets_screen.dart';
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
      child: const MaterialApp(home: WalletsScreen()),
    );

void main() {
  testWidgets('a wallet is added with its chosen type', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.text('GCash'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('New wallet'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('wallet-name')), 'Maya');
    await tester.tap(find.byKey(const ValueKey('wallet-type-ewallet')));
    await tester.pump();
    await tester.tap(find.text('Add wallet'));
    await tester.pumpAndSettle();

    expect(find.text('Maya'), findsOneWidget);
    // GCash and the new Maya wallet are both e-wallets.
    expect(find.text('E-wallet'), findsNWidgets(2));
  });

  testWidgets('an empty wallet is deleted after confirmation', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byTooltip('Delete wallet').last);
    await tester.pumpAndSettle();

    expect(find.text('Delete wallet?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Cash'), findsNothing);
  });

  testWidgets('a wallet holding money is not deleted', (tester) async {
    final initial = LedgerState.empty(DateTime(2026, 12, 1)).copyWith(
      accounts: const [
        Account(
          id: 'gcash',
          name: 'GCash',
          balance: 500,
          type: WalletType.ewallet,
        ),
        Account(id: 'cash', name: 'Cash', balance: 0),
      ],
    );
    await tester.pumpWidget(_app(initial));
    await tester.tap(find.byTooltip('Delete wallet').first);
    await tester.pumpAndSettle();

    expect(find.text('Wallet has money'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('GCash'), findsOneWidget);
  });
}
