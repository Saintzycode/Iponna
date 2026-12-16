import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/screens/insights/insights_screen.dart';
import 'package:iponna/state/ledger.dart';
import 'package:iponna/state/ledger_store.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryStore implements LedgerStore {
  LedgerState? _state;

  @override
  LedgerState? load() => _state;

  @override
  Future<void> save(LedgerState state) async => _state = state;
}

Widget _app() => ProviderScope(
      overrides: [
        ledgerStoreProvider.overrideWithValue(_MemoryStore()),
      ],
      child: const MaterialApp(home: Scaffold(body: InsightsScreen())),
    );

void main() {
  testWidgets('the menu opens month navigation', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.textContaining('this month'), findsOneWidget);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    expect(find.text('Choose month'), findsOneWidget);
    expect(find.text('Back to this month'), findsNothing);

    await tester.tap(find.text('Choose month'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a month'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
  });
}
