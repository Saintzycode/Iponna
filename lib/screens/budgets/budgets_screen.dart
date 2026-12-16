import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../models/category.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../theme/category_icon.dart';
import '../../widgets/app_card.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/section_header.dart';
import '../../widgets/limit_sheet.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    final top = ledger.topCategory;
    final percent = (ledger.budgetUsed * 100).round();
    // Every category stays tappable so a fresh ledger can set its first limit.
    final categories = ledger.expenseCategories;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _Header(month: currentMonthName()),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${currentMonthName()} budget', style: AppType.meta),
                    Text('$percent% used', style: AppType.meta),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(formatPeso(ledger.spentThisMonth), style: AppType.figure),
                    const SizedBox(width: 8),
                    Text('of ${formatPeso(ledger.monthlyBudget)}', style: AppType.meta),
                  ],
                ),
                const SizedBox(height: 12),
                ProgressBar(value: ledger.budgetUsed, accent: true),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${formatPeso(ledger.remainingBudget)} left', style: AppType.meta),
                    Text('${daysLeftInMonth()} days to go', style: AppType.meta),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: 'Categories',
            trailing: Text(
              '${ledger.categoryBudgets.length} active',
              style: AppType.meta,
            ),
          ),
          const SizedBox(height: 12),
          for (final category in categories) ...[
            InkWell(
              onTap: () => _editBudget(
                context,
                ref,
                category,
                ledger.categoryBudgets[category.id] ?? 0,
              ),
              borderRadius: BorderRadius.circular(8),
              child: _CategoryRow(
                category: category,
                spent: ledger.spentIn(category.id),
                limit: ledger.categoryBudgets[category.id] ?? 0,
                primary: category.id == top,
              ),
            ),
            const SizedBox(height: 16),
          ],
          _PaceTip(ledger: ledger),
        ],
      ),
    );
  }

  void _editBudget(
    BuildContext context,
    WidgetRef ref,
    LedgerCategory category,
    double current,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.screen,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LimitSheet(
        title: '${category.label} budget',
        current: current,
        onSave: (value) => ref
            .read(ledgerProvider.notifier)
            .setCategoryBudget(category.id, value),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.month});

  final String month;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Budgets', style: AppType.title),
        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(month, style: AppType.value),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.spent,
    required this.limit,
    required this.primary,
  });

  final LedgerCategory category;
  final double spent;
  final double limit;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final hasLimit = limit > 0;
    final progress = hasLimit ? spent / limit : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.raised,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                categoryIcon(category.icon),
                size: 16,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(category.label, style: AppType.rowTitle),
                      Text(
                        hasLimit ? '${(progress * 100).round()}%' : 'No limit',
                        style: AppType.meta,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasLimit
                        ? '${formatPeso(spent)} of ${formatPeso(limit)}'
                        : '${formatPeso(spent)} spent',
                    style: AppType.meta,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ProgressBar(value: progress, accent: primary),
      ],
    );
  }
}

class _PaceTip extends StatelessWidget {
  const _PaceTip({required this.ledger});

  final LedgerState ledger;

  @override
  Widget build(BuildContext context) {
    final day = DateTime.now().day;
    final remainingDays = daysLeftInMonth();
    final dailyPace = day == 0 ? 0.0 : ledger.spentThisMonth / day;
    final projected = ledger.spentThisMonth + dailyPace * remainingDays;
    final spare = ledger.monthlyBudget - projected;
    final message = spare >= 0
        ? "At this rate you'll finish the month with about ${formatPeso(spare)} to spare."
        : "At this rate you'll go about ${formatPeso(-spare)} over budget.";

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
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              size: 16,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('On pace', style: AppType.section),
                const SizedBox(height: 2),
                Text(
                  message,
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
}
