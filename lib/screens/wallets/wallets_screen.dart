import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../models/account.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../theme/wallet_icon.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/entry_sheet.dart';
import '../../widgets/section_header.dart';

/// Lists every wallet with its own balance, and lets the user add or remove
/// wallets. Wallets live in the ledger, so each keeps its own amount.
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    final accounts = ledger.accounts;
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
                    child: Text('Wallets', style: AppType.section),
                  ),
                ),
                AppIconButton(
                  icon: Icons.add_rounded,
                  label: 'Add wallet',
                  onTap: () => _addWallet(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total across ${accounts.length} wallets',
                    style: AppType.meta,
                  ),
                  const SizedBox(height: 6),
                  Text(formatPeso(ledger.balance), style: AppType.heroFigure),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      for (final type in WalletType.values)
                        if (accounts.where((a) => a.type == type).length
                            case final count when count > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(type.icon, size: 12, color: AppColors.muted),
                              const SizedBox(width: 4),
                              Text(
                                '$count ${type.label.toLowerCase()}',
                                style: AppType.meta,
                              ),
                            ],
                          ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Your wallets',
              trailing: Text('${accounts.length}', style: AppType.meta),
            ),
            const SizedBox(height: 12),
            for (final account in accounts) ...[
              _WalletCard(
                account: account,
                onDelete: () => _deleteWallet(context, ref, account),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              'Choose a wallet when you add an expense or income. '
              'Each wallet keeps its own balance.',
              style: AppType.meta,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addWallet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.screen,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddWalletSheet(),
    );
  }

  Future<void> _deleteWallet(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    if (account.balance != 0) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Wallet has money'),
          content: Text(
            '"${account.name}" still holds ${formatPeso(account.balance)}. '
            'Transfer it to another wallet first, then delete it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    if (ref.read(ledgerProvider).accounts.length <= 1) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Keep at least one wallet')),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete wallet?'),
        content: Text('Remove "${account.name}" from your wallets.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(ledgerProvider.notifier).removeWallet(account.id);
    }
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.account, required this.onDelete});

  final Account account;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(account.type.icon, size: 18, color: AppColors.muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account.name, style: AppType.rowTitle),
                const SizedBox(height: 2),
                Text(account.type.label, style: AppType.meta),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatPeso(account.balance), style: AppType.figure.copyWith(fontSize: 16)),
              Text('balance', style: AppType.meta),
            ],
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete wallet',
            iconSize: 16,
            visualDensity: VisualDensity.compact,
            color: AppColors.muted,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

/// Names a wallet and picks its type.
class _AddWalletSheet extends ConsumerStatefulWidget {
  const _AddWalletSheet();

  @override
  ConsumerState<_AddWalletSheet> createState() => _AddWalletSheetState();
}

class _AddWalletSheetState extends ConsumerState<_AddWalletSheet> {
  final _name = TextEditingController();
  WalletType _type = WalletType.cash;

  @override
  void initState() {
    super.initState();
    _name.addListener(_refresh);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool get _canSave => _name.text.trim().isNotEmpty;

  void _save() {
    if (!_canSave) return;
    ref
        .read(ledgerProvider.notifier)
        .addWallet(name: _name.text.trim(), type: _type);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EntrySheetHeader(
                title: 'New wallet',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(_type.icon, size: 18, color: AppColors.muted),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          key: const Key('wallet-name'),
                          controller: _name,
                          autofocus: true,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _save(),
                          style: AppType.rowTitle,
                          cursorColor: AppColors.accent,
                          decoration: InputDecoration(
                            hintText: 'Wallet name',
                            hintStyle: AppType.rowTitle
                                .copyWith(color: AppColors.muted),
                            border: InputBorder.none,
                            isCollapsed: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Wallet type', style: AppType.meta),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final type in WalletType.values) ...[
                    if (type != WalletType.values.first)
                      const SizedBox(width: 8),
                    Expanded(
                      child: _TypeTile(
                        key: ValueKey('wallet-type-${type.name}'),
                        type: type,
                        selected: _type == type,
                        onTap: () => setState(() => _type = type),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              EntrySaveButton(
                label: 'Add wallet',
                enabled: _canSave,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    super.key,
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final WalletType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: selected ? AppColors.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.hairlineStrong : AppColors.hairline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type.icon,
              size: 16,
              color: selected ? AppColors.text : AppColors.muted,
            ),
            const SizedBox(width: 6),
            Text(
              type.label,
              style: AppType.navLabel.copyWith(
                fontSize: 12,
                color: selected ? AppColors.text : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
