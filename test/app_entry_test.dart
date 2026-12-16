import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iponna/app.dart';
import 'package:iponna/state/ledger.dart';
import 'package:iponna/state/ledger_store.dart';
import 'package:iponna/state/prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements LedgerStore {
  LedgerState? _state;

  @override
  LedgerState? load() => _state;

  @override
  Future<void> save(LedgerState state) async => _state = state;
}

void main() {
  testWidgets('first run shows the tour and skipping opens the app',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          ledgerStoreProvider.overrideWithValue(_MemoryStore()),
        ],
        child: const IponnaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Ipon na!'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
    expect(prefs.getBool('iponna.onboarding.v1'), isTrue);
  });
}
