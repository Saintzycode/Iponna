/// What produced an in-app notification. The order is the display order:
/// the more urgent kinds come first.
enum AlertKind {
  budgetOver,
  categoryOver,
  budgetNear,
  categoryNear,
  goalReached,
  goalNear,
  backup,
}

/// One row on the Notifications screen, derived from the current ledger.
class LedgerAlert {
  const LedgerAlert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
  });

  final String id;
  final AlertKind kind;
  final String title;
  final String body;
}
