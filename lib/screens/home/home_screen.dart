import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../models/transaction.dart';
import '../../state/ledger.dart';
import '../../state/notifications.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/section_header.dart';
import '../../widgets/transaction_row.dart';
import '../add_expense/add_expense_screen.dart';
import '../add_income/add_income_screen.dart';
import '../goals/goals_screen.dart';
import '../transfer/transfer_screen.dart';
import '../notifications/notifications_screen.dart';
import '../transactions/transactions_screen.dart';
import '../wallets/wallets_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const _Header(),
          const SizedBox(height: 16),
          _BalanceCard(ledger: ledger),
          const SizedBox(height: 16),
          _QuickActions(
            onExpense: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => const AddExpenseScreen(),
              ),
            ),
            onIncome: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => const AddIncomeScreen(),
              ),
            ),
            onGoals: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => const GoalsScreen(),
              ),
            ),
            onTransfer: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => const TransferScreen(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SpendingCard(ledger: ledger),
          const SizedBox(height: 20),
          _RecentSection(
            ledger: ledger,
            transactions: ledger.sortedByDate.take(3).toList(),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasAlerts = ref.watch(alertsProvider).isNotEmpty;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(currentMonthName(), style: AppType.title),
              const SizedBox(height: 2),
              Text(todayLabel(), style: AppType.meta),
            ],
          ),
        ),
        AppIconButton(
          icon: hasAlerts
              ? Icons.notifications_active_outlined
              : Icons.notifications_none_rounded,
          label: 'Notifications',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => const NotificationsScreen(),
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.ledger});

  final LedgerState ledger;

  @override
  Widget build(BuildContext context) {
    final net = ledger.incomeThisMonth - ledger.spentThisMonth;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => const WalletsScreen(),
        ),
      ),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Total balance', style: AppType.meta),
                const Spacer(),
                Text('${ledger.accounts.length} wallets', style: AppType.meta),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 14,
                  color: AppColors.muted,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(formatPeso(ledger.balance), style: AppType.heroFigure),
            const SizedBox(height: 4),
            Text(
              '${net >= 0 ? '+' : ''}${formatPeso(net)} net this month',
              style: AppType.meta.copyWith(
                color: net >= 0 ? AppColors.positive : AppColors.negative,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _Stat(label: 'Income', value: ledger.incomeThisMonth),
                const SizedBox(width: 16),
                _Stat(label: 'Spent', value: ledger.spentThisMonth),
                const SizedBox(width: 16),
                _Stat(label: 'Saved', value: ledger.savingsThisMonth),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppType.meta),
        const SizedBox(height: 2),
        Text(formatPeso(value), style: AppType.value),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onExpense,
    required this.onIncome,
    required this.onTransfer,
    required this.onGoals,
  });

  final VoidCallback onExpense;
  final VoidCallback onIncome;
  final VoidCallback onTransfer;
  final VoidCallback onGoals;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.add_rounded,
            label: 'Expense',
            primary: true,
            onTap: onExpense,
          ),
        ),
        Expanded(
          child: _QuickAction(
            icon: Icons.south_west_rounded,
            label: 'Income',
            onTap: onIncome,
          ),
        ),
        Expanded(
          child: _QuickAction(
            icon: Icons.swap_horiz_rounded,
            label: 'Transfer',
            onTap: onTransfer,
          ),
        ),
        Expanded(
          child: _QuickAction(
            icon: Icons.flag_outlined,
            label: 'Goals',
            onTap: onGoals,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: primary ? AppColors.accent : AppColors.raised,
                borderRadius: BorderRadius.circular(10),
                border: primary ? null : Border.all(color: AppColors.hairline),
              ),
              child: Icon(
                icon,
                size: 18,
                color: primary ? AppColors.accentInk : AppColors.secondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppType.navLabel.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpendingCard extends StatelessWidget {
  const _SpendingCard({required this.ledger});

  final LedgerState ledger;

  @override
  Widget build(BuildContext context) {
    final percent = (ledger.budgetUsed * 100).round();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('This month', style: AppType.section),
              Text('$percent%', style: AppType.meta),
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
    );
  }
}

class _RecentSection extends StatelessWidget {
  const _RecentSection({required this.ledger, required this.transactions});

  final LedgerState ledger;
  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Recent',
          trailing: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => const TransactionsScreen(),
              ),
            ),
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'See all',
              style: AppType.navLabel.copyWith(color: AppColors.secondary),
            ),
          ),
        ),
        const SizedBox(height: 4),
        if (transactions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No transactions yet. Tap Expense to add your first one.',
              style: AppType.body.copyWith(
                fontSize: 12,
                color: AppColors.secondary,
              ),
            ),
          )
        else
          for (var i = 0; i < transactions.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.hairline),
            TransactionRow(
              transaction: transactions[i],
              category: ledger.categoryById(transactions[i].category),
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
          ],
      ],
    );
  }
}

