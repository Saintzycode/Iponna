import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/alert_notifier.dart';
import '../state/app_lock.dart';
import '../state/notifications.dart';
import '../state/prefs.dart';

/// Posts an OS notification once per new alert, and remembers what was shown
/// so the same alert is not posted again on every rebuild or resume.
class AlertWatcher extends ConsumerStatefulWidget {
  const AlertWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AlertWatcher> createState() => _AlertWatcherState();
}

class _AlertWatcherState extends ConsumerState<AlertWatcher>
    with WidgetsBindingObserver {
  static const shownKey = 'iponna.shownAlerts.v1';
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  Future<void> _sync() async {
    if (_syncing || !mounted) return;
    // Never put ledger details on a locked screen.
    if (ref.read(appLockProvider).locked) return;
    _syncing = true;
    try {
      final alerts = ref.read(alertsProvider);
      final prefs = ref.read(prefsProvider);
      final shown = (prefs.getStringList(shownKey) ?? const []).toSet();
      final notifier = ref.read(alertNotifierProvider);
      for (final alert in freshAlerts(alerts, shown)) {
        await notifier.show(alert);
      }
      await prefs.setStringList(
        shownKey,
        [for (final alert in alerts) alert.id],
      );
    } catch (_) {
      // Notifications are best-effort; never block the app.
    } finally {
      _syncing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(alertsProvider, (_, _) => _sync());
    // Alerts held back while locked are posted once the app unlocks.
    ref.listen(appLockProvider, (_, next) {
      if (!next.locked) _sync();
    });
    return widget.child;
  }
}
