import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../models/transaction.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../theme/category_icon.dart';
import '../../theme/wallet_icon.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/entry_sheet.dart';
import '../../widgets/transaction_row.dart';

bool _sameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

/// Full history with search, month and category filters.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();
  String _query = '';
  DateTime? _month;
  String? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openDetails(Transaction transaction) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.screen,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _TransactionDetails(transaction: transaction),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    final all = ledger.sortedByDate;

    final months = <DateTime>[];
    for (final transaction in all) {
      final key = DateTime(transaction.date.year, transaction.date.month);
      if (months.isEmpty || !_sameMonth(months.last, key)) months.add(key);
    }
    final categoryIds = {for (final transaction in all) transaction.category};

    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final transaction in all)
        if ((_month == null || _sameMonth(transaction.date, _month!)) &&
            (_categoryId == null || transaction.category == _categoryId) &&
            (query.isEmpty ||
                transaction.title.toLowerCase().contains(query) ||
                ledger
                    .categoryById(transaction.category)
                    .label
                    .toLowerCase()
                    .contains(query)))
          transaction,
    ];
    final groups = <DateTime, List<Transaction>>{};
    for (final transaction in filtered) {
      final day = DateTime(
        transaction.date.year,
        transaction.date.month,
        transaction.date.day,
      );
      groups.putIfAbsent(day, () => []).add(transaction);
    }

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
                    child: Text('Transactions', style: AppType.section),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 16),
            _SearchField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              onClear: () {
                _search.clear();
                setState(() => _query = '');
              },
            ),
            if (months.length > 1) ...[
              const SizedBox(height: 12),
              _FilterRow(
                labels: [
                  'All months',
                  for (final month in months) monthLabel(month),
                ],
                selectedIndex: _month == null
                    ? 0
                    : 1 +
                        months.indexWhere(
                          (month) => _sameMonth(month, _month!),
                        ),
                onSelected: (index) => setState(
                  () => _month = index == 0 ? null : months[index - 1],
                ),
              ),
            ],
            if (categoryIds.length > 1) ...[
              const SizedBox(height: 8),
              _FilterRow(
                labels: [
                  'All categories',
                  for (final id in categoryIds) ledger.categoryById(id).label,
                ],
                selectedIndex: _categoryId == null
                    ? 0
                    : 1 +
                        categoryIds.toList().indexOf(_categoryId!),
                onSelected: (index) => setState(
                  () => _categoryId =
                      index == 0 ? null : categoryIds.toList()[index - 1],
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (filtered.isEmpty)
              _EmptyState(hasAny: all.isNotEmpty)
            else
              for (final entry in groups.entries) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(relativeDay(entry.key), style: AppType.meta),
                ),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < entry.value.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.hairline,
                          ),
                        TransactionRow(
                          transaction: entry.value[i],
                          category:
                              ledger.categoryById(entry.value[i].category),
                          onTap: () => _openDetails(entry.value[i]),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.search_rounded, size: 18, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: AppType.body,
                cursorColor: AppColors.accent,
                decoration: InputDecoration(
                  hintText: 'Search transactions',
                  hintStyle: AppType.body.copyWith(color: AppColors.muted),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),
            if (controller.text.isNotEmpty)
              IconButton(
                onPressed: onClear,
                tooltip: 'Clear search',
                iconSize: 16,
                visualDensity: VisualDensity.compact,
                color: AppColors.muted,
                icon: const Icon(Icons.close_rounded),
              )
            else
              const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            InkWell(
              onTap: () => onSelected(i),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selectedIndex
                      ? AppColors.raised
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: i == selectedIndex
                        ? AppColors.hairlineStrong
                        : AppColors.hairline,
                  ),
                ),
                child: Text(
                  labels[i],
                  style: AppType.navLabel.copyWith(
                    fontSize: 12,
                    color: i == selectedIndex
                        ? AppColors.text
                        : AppColors.muted,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasAny});

  final bool hasAny;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasAny ? 'Nothing matches' : 'No transactions yet',
            style: AppType.rowTitle,
          ),
          const SizedBox(height: 4),
          Text(
            hasAny
                ? 'Try another search, month or category.'
                : 'Add an expense or income and it will show up here.',
            style: AppType.meta,
          ),
        ],
      ),
    );
  }
}

class _TransactionDetails extends ConsumerWidget {
  const _TransactionDetails({required this.transaction});

  final Transaction transaction;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete transaction?'),
        content: const Text(
          'The entry is removed and its amount is returned to the wallet.',
        ),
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
    if (confirmed != true) return;
    ref.read(ledgerProvider.notifier).deleteTransaction(transaction.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    final category = ledger.categoryById(transaction.category);
    final wallet = transaction.accountId == null
        ? null
        : ledger.accountById(transaction.accountId!);
    final expense = transaction.isExpense;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EntrySheetHeader(
              title: 'Transaction',
              onClose: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 16),
            Text(expense ? 'Expense' : 'Income', style: AppType.meta),
            const SizedBox(height: 4),
            Text(
              expense
                  ? formatPeso(transaction.amount)
                  : '+${formatPeso(transaction.amount)}',
              style: AppType.display.copyWith(
                color: expense ? AppColors.text : AppColors.positive,
              ),
            ),
            const SizedBox(height: 8),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.hairlineStrong,
            ),
            const SizedBox(height: 8),
            _DetailRow(
              icon: categoryIcon(category.icon),
              label: 'Category',
              value: category.label,
            ),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Date',
              value: '${relativeDay(transaction.date)} ${transaction.date.year}',
            ),
            if (wallet != null)
              _DetailRow(
                icon: wallet.type.icon,
                label: 'Wallet',
                value: wallet.name,
              ),
            const SizedBox(height: 20),
            if (transaction.accountId != null)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => _delete(context, ref),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete transaction'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.negative,
                    side: const BorderSide(color: AppColors.hairlineStrong),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: AppType.section,
                  ),
                ),
              )
            else
              Text(
                "This entry was saved before wallets were tracked, so its "
                "wallet can't be restored. It stays in your history.",
                style: AppType.meta,
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.muted),
          const SizedBox(width: 12),
          Text(label, style: AppType.meta),
          const Spacer(),
          Text(value, style: AppType.value),
        ],
      ),
    );
  }
}
