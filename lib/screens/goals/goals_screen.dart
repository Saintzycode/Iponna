import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_input.dart';
import '../../core/money.dart';
import '../../models/savings_goal.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/amount_keypad.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/entry_sheet.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/section_header.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    final goals = ledger.goals;
    final ongoing = goals.where((goal) => !goal.isComplete).toList();
    final completed = goals.where((goal) => goal.isComplete).toList();
    final saved = goals.fold(0.0, (sum, goal) => sum + goal.saved);
    final target = goals.fold(0.0, (sum, goal) => sum + goal.target);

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
                    child: Text('Goals', style: AppType.section),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Set aside', style: AppType.meta),
                  const SizedBox(height: 6),
                  Text(formatPeso(saved), style: AppType.heroFigure),
                  const SizedBox(height: 4),
                  Text(
                    'of ${formatPeso(target)} across ${goals.length} goals',
                    style: AppType.meta,
                  ),
                  const SizedBox(height: 12),
                  ProgressBar(
                    value: target == 0 ? 0 : saved / target,
                    accent: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Your goals',
              trailing: TextButton(
                onPressed: () => _newGoal(context),
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'New goal',
                  style: AppType.navLabel.copyWith(color: AppColors.secondary),
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (goals.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'No goals yet. Create one to start setting money aside.',
                  style: AppType.body.copyWith(
                    fontSize: 12,
                    color: AppColors.secondary,
                  ),
                ),
              )
            else ...[
              for (var i = 0; i < ongoing.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.hairline,
                  ),
                _GoalRow(
                  goal: ongoing[i],
                  primary: i == 0,
                  onTap: () => _contribute(context, ongoing[i]),
                  onDelete: () => _deleteGoal(context, ref, ongoing[i]),
                ),
              ],
              if (completed.isNotEmpty) ...[
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Completed',
                  trailing: Text(
                    '${completed.length} done',
                    style: AppType.meta,
                  ),
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < completed.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.hairline,
                    ),
                  _GoalRow(
                    goal: completed[i],
                    primary: false,
                    onTap: () => _contribute(context, completed[i]),
                    onDelete: () => _deleteGoal(context, ref, completed[i]),
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _contribute(BuildContext context, SavingsGoal goal) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.screen,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ContributeSheet(goal: goal),
    );
  }

  Future<void> _deleteGoal(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete goal?'),
        content: Text(
          '"${goal.name}" and its saved progress will be removed. '
          'Your transactions are not affected.',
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
    if (confirmed == true) {
      ref.read(ledgerProvider.notifier).deleteGoal(goal.id);
    }
  }

  Future<void> _newGoal(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.screen,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _NewGoalSheet(),
    );
  }
}

/// Creates a goal: name it, set the target, and confirm.
///
/// Owns its text controllers so they outlive the sheet's closing animation.
class _NewGoalSheet extends ConsumerStatefulWidget {
  const _NewGoalSheet();

  @override
  ConsumerState<_NewGoalSheet> createState() => _NewGoalSheetState();
}

class _NewGoalSheetState extends ConsumerState<_NewGoalSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.addListener(_refresh);
    _target.addListener(_refresh);
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  double get _targetValue => double.tryParse(_target.text.trim()) ?? 0;

  bool get _canSave => _name.text.trim().isNotEmpty && _targetValue > 0;

  String get _hint {
    if (_name.text.trim().isEmpty) return 'Give your goal a name.';
    if (_targetValue <= 0) return 'Set how much you want to save.';
    return 'You can add money to this goal any time from Goals.';
  }

  void _save() {
    if (!_canSave) return;
    ref
        .read(ledgerProvider.notifier)
        .addGoal(name: _name.text.trim(), target: _targetValue);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final amountColor = _canSave ? AppColors.accent : AppColors.text;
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
                title: 'New goal',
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
                      const Icon(
                        Icons.flag_outlined,
                        size: 18,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          key: const Key('goal-name'),
                          controller: _name,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          style: AppType.rowTitle,
                          cursorColor: AppColors.accent,
                          decoration: InputDecoration(
                            hintText: 'Goal name',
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
              Text('Target amount', style: AppType.meta),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '₱',
                    style: AppType.display.copyWith(color: amountColor),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      key: const Key('goal-target'),
                      controller: _target,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _save(),
                      style: AppType.display.copyWith(color: amountColor),
                      cursorColor: AppColors.accent,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: AppType.display
                            .copyWith(color: AppColors.bar),
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.hairlineStrong,
              ),
              const SizedBox(height: 10),
              Text(_hint, style: AppType.meta),
              const SizedBox(height: 20),
              EntrySaveButton(
                label: 'Create goal',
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

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.goal,
    required this.primary,
    required this.onTap,
    required this.onDelete,
  });

  final SavingsGoal goal;
  final bool primary;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final complete = goal.isComplete;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
        child: Column(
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
                    complete
                        ? Icons.check_rounded
                        : Icons.flag_outlined,
                    size: 16,
                    color: complete ? AppColors.positive : AppColors.muted,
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
                          Expanded(
                            child: Text(
                              goal.name,
                              style: AppType.rowTitle,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            complete
                                ? 'Done'
                                : '${(goal.progress * 100).round()}%',
                            style: AppType.meta.copyWith(
                              color: complete
                                  ? AppColors.positive
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatPeso(goal.saved)} of ${formatPeso(goal.target)}',
                        style: AppType.meta,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete goal',
                  iconSize: 16,
                  visualDensity: VisualDensity.compact,
                  color: AppColors.muted,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ProgressBar(value: goal.progress, accent: primary),
          ],
        ),
      ),
    );
  }
}

class _ContributeSheet extends ConsumerStatefulWidget {
  const _ContributeSheet({required this.goal});

  final SavingsGoal goal;

  @override
  ConsumerState<_ContributeSheet> createState() => _ContributeSheetState();
}

class _ContributeSheetState extends ConsumerState<_ContributeSheet> {
  final _amount = AmountInput();

  void _save() {
    if (_amount.value <= 0) return;
    ref
        .read(ledgerProvider.notifier)
        .contributeToGoal(widget.goal.id, _amount.value);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EntrySheetHeader(
              title: 'Add to ${widget.goal.name}',
              onClose: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 16),
            Text(
              'Saved · ${formatPeso(widget.goal.saved)} of ${formatPeso(widget.goal.target)}',
              style: AppType.meta,
            ),
            const SizedBox(height: 4),
            Text(_amount.display, style: AppType.display),
            const SizedBox(height: 8),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.hairlineStrong,
            ),
            const SizedBox(height: 8),
            Text('How much do you want to set aside?', style: AppType.meta),
            const SizedBox(height: 16),
            AmountKeypad(onKey: (key) => setState(() => _amount.press(key))),
            const SizedBox(height: 16),
            EntrySaveButton(
              label: 'Set aside',
              enabled: _amount.value > 0,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
