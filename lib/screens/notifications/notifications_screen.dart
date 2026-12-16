import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/alert.dart';
import '../../state/notifications.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_icon_button.dart';

/// In-app alerts about budgets, goals and backups.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsProvider);
    return Scaffold(
      backgroundColor: AppColors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                AppIconButton(
                  icon: Icons.close_rounded,
                  label: 'Close',
                  onTap: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Center(
                    child: Text('Notifications', style: AppType.section),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 16),
            if (alerts.isEmpty)
              const _AllCaughtUp()
            else
              for (final alert in alerts) ...[
                _AlertCard(alert: alert),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _AllCaughtUp extends StatelessWidget {
  const _AllCaughtUp();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 16,
              color: AppColors.positive,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('All caught up', style: AppType.rowTitle),
                const SizedBox(height: 2),
                Text(
                  'No budget, goal or backup alerts right now.',
                  style: AppType.meta,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final LedgerAlert alert;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style(alert.kind);
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: AppType.rowTitle),
                const SizedBox(height: 2),
                Text(
                  alert.body,
                  style: AppType.body.copyWith(
                    fontSize: 12,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color) _style(AlertKind kind) => switch (kind) {
        AlertKind.budgetOver ||
        AlertKind.categoryOver =>
          (Icons.trending_up_rounded, AppColors.negative),
        AlertKind.budgetNear ||
        AlertKind.categoryNear =>
          (Icons.trending_up_rounded, AppColors.accent),
        AlertKind.goalReached => (Icons.flag_rounded, AppColors.positive),
        AlertKind.goalNear => (Icons.flag_outlined, AppColors.accent),
        AlertKind.backup => (Icons.download_outlined, AppColors.secondary),
      };
}
