import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_input.dart';
import '../../state/ledger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/amount_keypad.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/entry_sheet.dart';
import '../../widgets/wallet_picker.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _amount = AmountInput();
  String? _fromId;
  String? _toId;

  Future<void> _pickAccount({required bool isFrom}) async {
    final accounts = ref.read(ledgerProvider).accounts;
    final selected = await showWalletPicker(
      context: context,
      accounts: accounts,
      selectedId: isFrom ? _fromId : _toId,
      title: isFrom ? 'Transfer from' : 'Transfer to',
    );
    if (selected == null) return;
    setState(() {
      if (isFrom) {
        _fromId = selected;
      } else {
        _toId = selected;
      }
    });
  }

  void _save(String fromId, String toId) {
    if (_amount.value <= 0) return;
    ref.read(ledgerProvider.notifier).transfer(
          fromId: fromId,
          toId: toId,
          amount: _amount.value,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    final accounts = ledger.accounts;
    final from = ledger.accountById(_fromId ?? accounts.first.id);
    final to = ledger.accountById(
      _toId ?? (accounts.length > 1 ? accounts[1].id : accounts.first.id),
    );
    final sameAccount = from.id == to.id;
    final insufficient = _amount.value > from.balance;
    final canSave = _amount.value > 0 && !sameAccount && !insufficient;
    final hint = sameAccount
        ? 'Choose two different accounts'
        : insufficient
            ? 'Not enough in ${from.name}'
            : '${from.name} → ${to.name}';

    return Scaffold(
      backgroundColor: AppColors.screen,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      child: Text('Transfer', style: AppType.section),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 16),
              WalletRow(
                label: 'From',
                account: from,
                onTap: () => _pickAccount(isFrom: true),
              ),
              const SizedBox(height: 8),
              Center(
                child: InkWell(
                  onTap: () => setState(() {
                    final previousFrom = from.id;
                    _fromId = to.id;
                    _toId = previousFrom;
                  }),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 40,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.raised,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: const Icon(
                      Icons.swap_vert_rounded,
                      size: 18,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              WalletRow(
                label: 'To',
                account: to,
                onTap: () => _pickAccount(isFrom: false),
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
                hint,
                style: AppType.meta.copyWith(
                  color: insufficient || sameAccount
                      ? AppColors.negative
                      : AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              AmountKeypad(onKey: (key) => setState(() => _amount.press(key))),
              const SizedBox(height: 16),
              EntrySaveButton(
                label: 'Transfer',
                enabled: canSave,
                onPressed: () => _save(from.id, to.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

