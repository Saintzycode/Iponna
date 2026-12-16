import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/money.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import '../theme/category_icon.dart';

/// One entry line: category mark, title, metadata and signed amount.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    required this.category,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
  });

  final Transaction transaction;
  final LedgerCategory category;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final expense = transaction.isExpense;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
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
                  Text(transaction.title, style: AppType.rowTitle),
                  const SizedBox(height: 2),
                  Text(
                    '${category.label} · ${relativeDay(transaction.date)}',
                    style: AppType.meta,
                  ),
                ],
              ),
            ),
            Text(
              expense
                  ? formatPeso(transaction.amount)
                  : '+${formatPeso(transaction.amount)}',
              style: AppType.rowAmount.copyWith(
                color: expense ? AppColors.text : AppColors.positive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
