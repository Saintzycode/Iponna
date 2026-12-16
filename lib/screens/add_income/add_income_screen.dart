import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_input.dart';
import '../../core/money.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/amount_keypad.dart';
import '../../widgets/category_picker.dart';
import '../../widgets/entry_sheet.dart';
import '../../widgets/wallet_picker.dart';

class AddIncomeScreen extends ConsumerStatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  ConsumerState<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends ConsumerState<AddIncomeScreen> {
  final _amount = AmountInput();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  String? _walletId;
  String? _categoryId;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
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
    if (_amount.value <= 0) return;
    final note = _note.text.trim();
    final ledger = ref.read(ledgerProvider);
    final category =
        ledger.categoryById(_categoryId ?? ledger.incomeCategories.first.id);
    ref.read(ledgerProvider.notifier).addIncome(
          title: note.isEmpty ? category.label : note,
          amount: _amount.value,
          categoryId: category.id,
          date: _date,
          accountId: _walletId,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    final wallet = ledger.accountById(_walletId ?? ledger.accounts.first.id);
    final category =
        ledger.categoryById(_categoryId ?? ledger.incomeCategories.first.id);
    return Scaffold(
      backgroundColor: AppColors.screen,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EntrySheetHeader(
                title: 'New income',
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
                'Balance after · ${formatPeso(ledger.balance + _amount.value)}',
                style: AppType.meta,
              ),
              const SizedBox(height: 16),
              CategoryGrid(
                categories: ledger.incomeCategories,
                selectedId: category.id,
                onSelected: (id) => setState(() => _categoryId = id),
              ),
              const SizedBox(height: 16),
              WalletRow(
                label: 'Deposit to',
                account: wallet,
                onTap: () async {
                  final picked = await showWalletPicker(
                    context: context,
                    accounts: ledger.accounts,
                    selectedId: wallet.id,
                    title: 'Deposit to',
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
              AmountKeypad(onKey: (key) => setState(() => _amount.press(key))),
              const SizedBox(height: 16),
              EntrySaveButton(
                label: 'Save income',
                enabled: _amount.value > 0,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
