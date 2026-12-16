import 'package:material_ui/material_ui.dart';

import '../core/amount_input.dart';
import '../core/money.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import 'amount_keypad.dart';
import 'entry_sheet.dart';

/// Bottom sheet that edits a peso limit (a category budget or the monthly one).
class LimitSheet extends StatefulWidget {
  const LimitSheet({
    super.key,
    required this.title,
    required this.current,
    required this.onSave,
  });

  final String title;
  final double current;
  final ValueChanged<double> onSave;

  @override
  State<LimitSheet> createState() => _LimitSheetState();
}

class _LimitSheetState extends State<LimitSheet> {
  final _amount = AmountInput();

  void _save() {
    if (_amount.value <= 0) return;
    widget.onSave(_amount.value);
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
              title: widget.title,
              onClose: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 16),
            Text('Current · ${formatPeso(widget.current)}', style: AppType.meta),
            const SizedBox(height: 4),
            Text(_amount.display, style: AppType.display),
            const SizedBox(height: 8),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.hairlineStrong,
            ),
            const SizedBox(height: 8),
            Text('Set a new monthly limit', style: AppType.meta),
            const SizedBox(height: 16),
            AmountKeypad(onKey: (key) => setState(() => _amount.press(key))),
            const SizedBox(height: 16),
            EntrySaveButton(
              label: 'Save',
              enabled: _amount.value > 0,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
