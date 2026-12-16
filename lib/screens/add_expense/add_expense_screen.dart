import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_input.dart';
import '../../core/money.dart';
import '../../models/category.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/amount_keypad.dart';
import '../../widgets/category_picker.dart';
import '../../widgets/entry_sheet.dart';
import '../../widgets/wallet_picker.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _amount = AmountInput();
  final _note = TextEditingController();
  String? _categoryId;
  DateTime _date = DateTime.now();
  String? _walletId;

  double get _value => _amount.value;

  LedgerCategory _categoryOf(LedgerState ledger) =>
      ledger.categoryById(_categoryId ?? ledger.expenseCategories.first.id);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _pressKey(String key) {
    setState(() => _amount.press(key));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (_value <= 0) return;
    final note = _note.text.trim();
    final category = _categoryOf(ref.read(ledgerProvider));
    ref.read(ledgerProvider.notifier).addExpense(
          title: note.isEmpty ? category.label : note,
          category: category.id,
          amount: _value,
          date: _date,
          accountId: _walletId,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    final wallet = ledger.accountById(_walletId ?? ledger.accounts.first.id);
    final category = _categoryOf(ledger);
    final limit = ledger.categoryBudgets[category.id];
    final remaining =
        limit == null ? null : limit - ledger.spentIn(category.id);

    return Scaffold(
      backgroundColor: AppColors.screen,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EntrySheetHeader(
                title: 'New expense',
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              Text('Amount', style: AppType.meta),
              const SizedBox(height: 4),
              Text(_amount.display, style: AppType.display),
              const SizedBox(height: 8),
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.hairlineStrong,
              ),
              const SizedBox(height: 8),
              Text(
                remaining == null
                    ? '${category.label} · no budget set'
                    : '${category.label} budget · ${formatPeso(remaining.clamp(0, double.infinity))} left',
                style: AppType.meta,
              ),
              const SizedBox(height: 16),
              CategoryGrid(
                categories: ledger.expenseCategories,
                selectedId: category.id,
                onSelected: (id) => setState(() => _categoryId = id),
              ),
              const SizedBox(height: 16),
              WalletRow(
                label: 'Wallet',
                account: wallet,
                onTap: () async {
                  final picked = await showWalletPicker(
                    context: context,
                    accounts: ledger.accounts,
                    selectedId: wallet.id,
                    title: 'Pay from',
                  );
                  if (picked != null) setState(() => _walletId = picked);
                },
              ),
              const SizedBox(height: 8),
              EntryDetailCard(
                date: _date,
                onPickDate: _pickDate,
                note: _note,
              ),
              const SizedBox(height: 16),
              AmountKeypad(onKey: _pressKey),
              const SizedBox(height: 16),
              EntrySaveButton(
                label: 'Save expense',
                enabled: _value > 0,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


