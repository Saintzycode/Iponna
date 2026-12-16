import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/models/savings_goal.dart';
import 'package:iponna/screens/goals/goals_screen.dart';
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
      child: const MaterialApp(home: GoalsScreen()),
    );

void main() {
  testWidgets('cancelling the new goal sheet shows no error', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('New goal'));
    await tester.pumpAndSettle();

    expect(find.text('Create goal'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Create goal'), findsNothing);
  });

  testWidgets('a named goal with a target is created', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('New goal'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('goal-name')), 'Bike');
    await tester.enterText(find.byKey(const Key('goal-target')), '10000');
    await tester.pump();

    await tester.tap(find.text('Create goal'));
    await tester.pumpAndSettle();

    expect(find.text('Bike'), findsOneWidget);
    expect(find.textContaining('₱10,000'), findsWidgets);
  });

  testWidgets('completed goals are separated and can be deleted',
      (tester) async {
    final initial = LedgerState.empty(DateTime(2026, 12, 1)).copyWith(
      goals: const [
        SavingsGoal(id: 'g1', name: 'Bike', target: 1000, saved: 400),
        SavingsGoal(id: 'g2', name: 'Laptop', target: 1000, saved: 1000),
      ],
    );
    await tester.pumpWidget(_app(initial));
    await tester.pumpAndSettle();

    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Bike'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Laptop'), findsNothing);
    expect(find.text('Completed'), findsNothing);
    expect(find.text('Bike'), findsOneWidget);
  });

  testWidgets('create stays disabled until the form is valid', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('New goal'));
    await tester.pumpAndSettle();

    FilledButton button() => tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Create goal'),
        );
    expect(button().onPressed, isNull);
    expect(find.text('Give your goal a name.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('goal-name')), 'Bike');
    await tester.pump();
    expect(button().onPressed, isNull);
    expect(find.text('Set how much you want to save.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('goal-target')), '500');
    await tester.pump();
    expect(button().onPressed, isNotNull);
  });
}
