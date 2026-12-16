import 'ledger.dart';

/// Persistence boundary for the ledger, so tests can swap the platform store.
abstract class LedgerStore {
  LedgerState? load();

  Future<void> save(LedgerState state);
}
