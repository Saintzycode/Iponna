import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../models/transaction.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/app_card.dart';

const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

enum _Range { week, month, year }

enum _InsightsAction { chooseMonth, backToNow }

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  _Range _range = _Range.month;

  /// The day the ranges are measured from: today, or the end of a past month.
  DateTime _anchor = DateTime.now();

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _anchor.year == now.year && _anchor.month == now.month;
  }

  Future<void> _chooseMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _anchor.isAfter(now) ? now : _anchor,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Choose a month',
    );
    if (picked == null || !mounted) return;
    setState(() => _anchor = anchorForMonth(picked, now));
  }

  void _onAction(_InsightsAction action) {
    switch (action) {
      case _InsightsAction.chooseMonth:
        _chooseMonth();
      case _InsightsAction.backToNow:
        setState(() => _anchor = DateTime.now());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    final data = _RangeData.from(ledger, _range, _anchor);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Insights', style: AppType.title),
                  const SizedBox(height: 2),
                  Text(
                    _isCurrentMonth
                        ? '${monthLabel(_anchor)} · this month'
                        : monthLabel(_anchor),
                    style: AppType.meta,
                  ),
                ],
              ),
              PopupMenuButton<_InsightsAction>(
                tooltip: 'More options',
                padding: EdgeInsets.zero,
                color: AppColors.card,
                onSelected: _onAction,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.hairline),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: _InsightsAction.chooseMonth,
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 18,
                          color: AppColors.muted,
                        ),
                        SizedBox(width: 12),
                        Text('Choose month'),
                      ],
                    ),
                  ),
                  if (!_isCurrentMonth)
                    const PopupMenuItem(
                      value: _InsightsAction.backToNow,
                      child: Row(
                        children: [
                          Icon(
                            Icons.restart_alt_rounded,
                            size: 18,
                            color: AppColors.muted,
                          ),
                          SizedBox(width: 12),
                          Text('Back to this month'),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: const Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _RangeSelector(
            value: _range,
            onChanged: (value) => setState(() => _range = value),
          ),
          const SizedBox(height: 12),
          _SummaryCard(data: data),
          const SizedBox(height: 12),
          _ChartCard(data: data),
          const SizedBox(height: 12),
          _CategoryCard(data: data),
        ],
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.value, required this.onChanged});

  final _Range value;
  final ValueChanged<_Range> onChanged;

  static const _labels = {
    _Range.week: 'Week',
    _Range.month: 'Month',
    _Range.year: 'Year',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _Range.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _Segment(
                label: _labels[_Range.values[i]]!,
                selected: _Range.values[i] == value,
                onTap: () => onChanged(_Range.values[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? AppColors.hairline : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: AppType.meta.copyWith(
            color: selected ? AppColors.text : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data});

  final _RangeData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spent in ${data.periodLabel}', style: AppType.meta),
          const SizedBox(height: 4),
          Text(formatPeso(data.total), style: AppType.figure),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('${data.count} transactions', style: AppType.meta),
              Text(' · ', style: AppType.meta),
              Text('${formatPeso(data.averagePerDay)} a day', style: AppType.meta),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.data});

  final _RangeData data;

  @override
  Widget build(BuildContext context) {
    final max = data.values.fold(0.0, (m, v) => v > m ? v : m);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(data.chartTitle, style: AppType.section),
              Text(data.periodLabel, style: AppType.meta),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 88,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < data.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 14,
                          height: max == 0
                              ? 2
                              : (data.values[i] / max * 88)
                                  .clamp(2.0, 88.0)
                                  .toDouble(),
                          decoration: BoxDecoration(
                            color: i == data.highlight
                                ? AppColors.accent
                                : AppColors.bar,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 1, color: AppColors.hairline),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < data.labels.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data.labels[i],
                    textAlign: TextAlign.center,
                    style: AppType.meta.copyWith(
                      fontSize: 10,
                      color: i == data.highlight
                          ? AppColors.text
                          : AppColors.muted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.data});

  final _RangeData data;

  Color _ramp(int index) =>
      AppColors.chartRamp[index % AppColors.chartRamp.length];

  @override
  Widget build(BuildContext context) {
    final entries = data.byCategory.entries.toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('By category', style: AppType.section),
              Text(data.periodLabel, style: AppType.meta),
            ],
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Text('No spending in this period', style: AppType.meta)
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    for (var i = 0; i < entries.length; i++) ...[
                      if (i > 0) const SizedBox(width: 2),
                      Expanded(
                        flex: (entries[i].value / data.total * 1000)
                            .round()
                            .clamp(1, 1000)
                            .toInt(),
                        child: ColoredBox(color: _ramp(i)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _ramp(i),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    data.categoryLabels[entries[i].key] ?? entries[i].key,
                    style: AppType.body.copyWith(color: AppColors.secondary),
                  ),
                  const Spacer(),
                  Text(
                    '${formatPeso(entries[i].value)} · ${(entries[i].value / data.total * 100).round()}%',
                    style: AppType.meta,
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RangeData {
  const _RangeData({
    required this.values,
    required this.labels,
    required this.periodLabel,
    required this.chartTitle,
    required this.highlight,
    required this.total,
    required this.count,
    required this.days,
    required this.byCategory,
    required this.categoryLabels,
  });

  final List<double> values;
  final List<String> labels;
  final String periodLabel;
  final String chartTitle;
  final int highlight;
  final double total;
  final int count;
  final int days;
  final Map<String, double> byCategory;
  final Map<String, String> categoryLabels;

  double get averagePerDay => days == 0 ? 0 : total / days;

  static _RangeData from(LedgerState ledger, _Range range, DateTime now) {
    final expenses = ledger.transactions.where((t) => t.isExpense).toList();
    final categoryLabels = {
      for (final category in ledger.categories) category.id: category.label,
    };
    switch (range) {
      case _Range.week:
        final start = DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 6));
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
        final values = List<double>.filled(7, 0);
        final labels = <String>[];
        for (var i = 0; i < 7; i++) {
          final day = start.add(Duration(days: i));
          labels.add(_weekdayLetters[day.weekday - 1]);
          values[i] = expenses
              .where((t) => _sameDay(t.date, day))
              .fold(0.0, (sum, t) => sum + t.amount.abs());
        }
        final inRange = expenses
            .where((t) => !t.date.isBefore(start) && !t.date.isAfter(end))
            .toList();
        return _RangeData(
          values: values,
          labels: labels,
          periodLabel: _sameDay(now, DateTime.now())
              ? 'This week'
              : 'Week ending ${shortDay(now)}',
          chartTitle: 'Daily spending',
          highlight: 6,
          total: _total(inRange),
          count: inRange.length,
          days: 7,
          byCategory: _group(inRange),
          categoryLabels: categoryLabels,
        );
      case _Range.month:
        final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
        final buckets = (daysInMonth / 7).ceil();
        final values = List<double>.filled(buckets, 0);
        final inRange = <Transaction>[];
        for (final t in expenses) {
          if (t.date.year != now.year || t.date.month != now.month) continue;
          inRange.add(t);
          final index = ((t.date.day - 1) ~/ 7).clamp(0, buckets - 1).toInt();
          values[index] += t.amount.abs();
        }
        return _RangeData(
          values: values,
          labels: [for (var i = 1; i <= buckets; i++) 'W$i'],
          periodLabel: monthLabel(now),
          chartTitle: 'Weekly spending',
          highlight: ((now.day - 1) ~/ 7).clamp(0, buckets - 1).toInt(),
          total: _total(inRange),
          count: inRange.length,
          days: now.day,
          byCategory: _group(inRange),
          categoryLabels: categoryLabels,
        );
      case _Range.year:
        final values = List<double>.filled(12, 0);
        final inRange = <Transaction>[];
        for (final t in expenses) {
          if (t.date.year != now.year) continue;
          inRange.add(t);
          values[t.date.month - 1] += t.amount.abs();
        }
        return _RangeData(
          values: values,
          labels: const ['J','F','M','A','M','J','J','A','S','O','N','D'],
          periodLabel: '${now.year}',
          chartTitle: 'Monthly spending',
          highlight: now.month - 1,
          total: _total(inRange),
          count: inRange.length,
          days: 365,
          byCategory: _group(inRange),
          categoryLabels: categoryLabels,
        );
    }
  }

  static double _total(List<Transaction> items) =>
      items.fold(0.0, (sum, t) => sum + t.amount.abs());

  static Map<String, double> _group(List<Transaction> items) {
    final map = <String, double>{};
    for (final t in items) {
      map.update(
        t.category,
        (value) => value + t.amount.abs(),
        ifAbsent: () => t.amount.abs(),
      );
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
