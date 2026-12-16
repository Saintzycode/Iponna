import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import 'app_icon_button.dart';

/// Header shared by the expense and income sheets.
class EntrySheetHeader extends StatelessWidget {
  const EntrySheetHeader({
    super.key,
    required this.title,
    required this.onClose,
  });

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconButton(icon: Icons.close_rounded, label: 'Close', onTap: onClose),
        Expanded(
          child: Center(child: Text(title, style: AppType.section)),
        ),
        const SizedBox(width: 40),
      ],
    );
  }
}

/// Date picker row plus note field, grouped on one card.
class EntryDetailCard extends StatelessWidget {
  const EntryDetailCard({
    super.key,
    required this.date,
    required this.onPickDate,
    required this.note,
  });

  final DateTime date;
  final VoidCallback onPickDate;
  final TextEditingController note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onPickDate,
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 12),
                  Text(relativeDay(date), style: AppType.value),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.hairline),
          SizedBox(
            height: 48,
            child: Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  size: 18,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: note,
                    style: AppType.body,
                    cursorColor: AppColors.accent,
                    decoration: InputDecoration(
                      hintText: 'Note',
                      hintStyle: AppType.body.copyWith(color: AppColors.muted),
                      border: InputBorder.none,
                      isCollapsed: true,
                    ),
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

/// Full-width primary action with a disabled state for empty amounts.
class EntrySaveButton extends StatelessWidget {
  const EntrySaveButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.accentInk,
          disabledBackgroundColor: AppColors.raised,
          disabledForegroundColor: AppColors.muted,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: AppType.section,
        ),
        child: Text(label),
      ),
    );
  }
}
