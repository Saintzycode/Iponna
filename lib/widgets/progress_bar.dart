import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A thin budget progress bar. [value] runs from 0 to 1; [accent] marks the
/// one figure that matters on the screen.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.accent = false,
    this.height = 4,
  });

  final double value;
  final bool accent;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: AppColors.raised,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: ColoredBox(
            color: accent ? AppColors.accent : AppColors.secondary,
          ),
        ),
      ),
    );
  }
}
