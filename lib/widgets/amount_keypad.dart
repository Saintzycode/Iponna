import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_type.dart';

/// Numeric keypad used by the expense and income sheets.
class AmountKeypad extends StatelessWidget {
  const AmountKeypad({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', 'del'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var r = 0; r < _keys.length; r++) ...[
          if (r > 0) const SizedBox(height: 4),
          Row(
            children: [
              for (var i = 0; i < _keys[r].length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _Key(
                    label: _keys[r][i],
                    onTap: () => onKey(_keys[r][i]),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 48,
        child: Center(
          child: label == 'del'
              ? const Icon(
                  Icons.backspace_outlined,
                  size: 18,
                  color: AppColors.secondary,
                )
              : Text(label, style: AppType.figure.copyWith(fontSize: 18)),
        ),
      ),
    );
  }
}
