import 'package:material_ui/material_ui.dart';

import '../core/money.dart';
import '../models/account.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import '../theme/wallet_icon.dart';
import 'app_card.dart';
import 'entry_sheet.dart';

/// Opens the wallet list and returns the chosen wallet id, or null if canceled.
Future<String?> showWalletPicker({
  required BuildContext context,
  required List<Account> accounts,
  required String? selectedId,
  required String title,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.screen,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EntrySheetHeader(
              title: title,
              onClose: () => Navigator.of(sheetContext).pop(),
            ),
            const SizedBox(height: 12),
            for (final account in accounts)
              InkWell(
                onTap: () => Navigator.of(sheetContext).pop(account.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Icon(account.type.icon, size: 18, color: AppColors.muted),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(account.name, style: AppType.rowTitle),
                      ),
                      Text(formatPeso(account.balance), style: AppType.value),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: selectedId == account.id
                            ? AppColors.accent
                            : Colors.transparent,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Tappable wallet row used by the entry and transfer screens.
class WalletRow extends StatelessWidget {
  const WalletRow({
    super.key,
    required this.label,
    required this.account,
    required this.onTap,
  });

  final String label;
  final Account account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.raised,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(account.type.icon, size: 16, color: AppColors.muted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppType.meta),
                    const SizedBox(height: 2),
                    Text(account.name, style: AppType.rowTitle),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatPeso(account.balance), style: AppType.value),
                  Text('balance', style: AppType.meta),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
