import 'package:material_ui/material_ui.dart';

import '../theme/app_type.dart';

/// Temporary body for screens that are not built yet.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppType.title),
            const SizedBox(height: 4),
            Text('Built in a later step', style: AppType.meta),
          ],
        ),
      ),
    );
  }
}
