import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/onboarding/onboarding_screen.dart';
import 'shell/app_shell.dart';
import 'state/onboarding.dart';
import 'theme/app_theme.dart';
import 'widgets/alert_watcher.dart';
import 'widgets/app_lock_gate.dart';

class IponnaApp extends StatelessWidget {
  const IponnaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Iponna',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const _AppEntry(),
    );
  }
}

/// Sends first-run users through the get-started tour, everyone else to the
/// shell, with the lock cover on top when app lock is on.
class _AppEntry extends ConsumerWidget {
  const _AppEntry();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarded = ref.watch(onboardingProvider);
    return AlertWatcher(
      child: AppLockGate(
        child: onboarded ? const AppShell() : const OnboardingScreen(),
      ),
    );
  }
}
