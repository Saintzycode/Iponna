import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../state/app_lock.dart';
import '../../state/backup.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/app_card.dart';
import '../../widgets/limit_sheet.dart';
import '../../widgets/section_header.dart';
import '../categories/categories_screen.dart';
import '../wallets/wallets_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    final lock = ref.watch(appLockProvider);
    final lastBackup = ref.watch(lastBackupProvider);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('Settings', style: AppType.title),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Preferences'),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Wallets',
                  value: '${ledger.accounts.length}',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      fullscreenDialog: true,
                      builder: (_) => const WalletsScreen(),
                    ),
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.hairline,
                ),
                _SettingsRow(
                  icon: Icons.category_outlined,
                  label: 'Categories',
                  value: '${ledger.categories.length}',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      fullscreenDialog: true,
                      builder: (_) => const CategoriesScreen(),
                    ),
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.hairline,
                ),
                _SettingsRow(
                  icon: Icons.savings_outlined,
                  label: 'Monthly budget',
                  value: formatPeso(ledger.monthlyBudget),
                  onTap: () =>
                      _editMonthlyBudget(context, ref, ledger.monthlyBudget),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Security'),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: appLockSupported
                ? _ToggleRow(
                    icon: Icons.lock_outline_rounded,
                    label: 'App lock',
                    subtitle:
                        'Ask for your passcode or biometrics when opening Iponna',
                    value: lock.enabled,
                    onChanged: (on) => _toggleAppLock(context, ref, on),
                  )
                : const _SettingsRow(
                    icon: Icons.lock_outline_rounded,
                    label: 'App lock',
                    value: 'Unavailable',
                  ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Data'),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.download_outlined,
                  label: 'Export backup',
                  value: lastBackupLabel(lastBackup),
                  onTap: () => _exportBackup(context, ref),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.hairline,
                ),
                _SettingsRow(
                  icon: Icons.upload_outlined,
                  label: 'Import backup',
                  value: 'JSON',
                  onTap: () => _importBackup(context, ref),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.hairline,
                ),
                _SettingsRow(
                  icon: Icons.restart_alt_rounded,
                  label: 'Clear all data',
                  value: '${ledger.transactions.length} entries',
                  onTap: () => _confirmReset(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'About'),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Iponna', style: AppType.section),
                const SizedBox(height: 2),
                Text('Budget tracker · v1.0.0', style: AppType.meta),
                const SizedBox(height: 8),
                Text(
                  'Your ledger is stored on this device only. Export a backup '
                  'so you can restore it after reinstalling.',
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

  void _editMonthlyBudget(BuildContext context, WidgetRef ref, double current) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.screen,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LimitSheet(
        title: 'Monthly budget',
        current: current,
        onSave: (value) =>
            ref.read(ledgerProvider.notifier).setMonthlyBudget(value),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Clear all data?'),
        content: const Text(
          'Your transactions, budgets and goals will be deleted from this device. '
          'Export a backup first if you want to keep them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    ref.read(ledgerProvider.notifier).clearAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All data cleared')),
    );
  }

  Future<void> _toggleAppLock(
    BuildContext context,
    WidgetRef ref,
    bool turnOn,
  ) async {
    final notifier = ref.read(appLockProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    if (turnOn) {
      if (!await notifier.isAvailable()) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Set a screen lock or biometrics on this device first'),
          ),
        );
        return;
      }
      final enabled = await notifier.enable();
      messenger.showSnackBar(
        SnackBar(
          content: Text(enabled ? 'App lock is on' : 'App lock was not enabled'),
        ),
      );
    } else {
      final disabled = await notifier.disable();
      messenger.showSnackBar(
        SnackBar(content: Text(disabled ? 'App lock is off' : 'App lock is still on')),
      );
    }
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final contents = ref.read(ledgerProvider.notifier).exportBackup();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await saveBackupFile(contents);
      if (saved) await ref.read(lastBackupProvider.notifier).markNow();
      messenger.showSnackBar(
        SnackBar(content: Text(saved ? 'Backup saved' : 'Backup canceled')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the backup')),
      );
    }
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final contents = await pickBackupFile();
      if (contents == null || !context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Restore backup?'),
          content: const Text(
            'This replaces your current transactions, budgets and goals with the backup.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Restore'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      ref.read(ledgerProvider.notifier).restoreBackup(contents);
      messenger.showSnackBar(
        const SnackBar(content: Text('Backup restored')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('That file is not a valid Iponna backup')),
      );
    }
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: 52,
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.muted),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: AppType.rowTitle)),
              Text(value, style: AppType.value),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.muted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppType.rowTitle),
                const SizedBox(height: 2),
                Text(subtitle, style: AppType.meta),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
