import 'package:material_ui/material_ui.dart';

/// Warm neutral ramp plus one amber accent, matching the Iponna design.
abstract final class AppColors {
  static const bg = Color(0xFF121110);
  static const screen = Color(0xFF181613);
  static const card = Color(0xFF201C18);
  static const raised = Color(0xFF29241E);
  static const raised2 = Color(0xFF332B22);
  static const text = Color(0xFFEFE9DE);
  static const secondary = Color(0xFFA9A196);
  static const muted = Color(0xFF8A8277);
  static const accent = Color(0xFFE3A557);
  static const accentInk = Color(0xFF241708);
  static const positive = Color(0xFF9CC7A5);
  static const negative = Color(0xFFD98A80);
  static const bar = Color(0xFF4C453B);

  /// 8% of the primary text color.
  static const hairline = Color(0x14EFE9DE);

  /// 14% of the primary text color.
  static const hairlineStrong = Color(0x24EFE9DE);

  /// Ranked steps for the category chart: the leader in accent, the rest in
  /// neutral steps of the text color.
  static const chartRamp = <Color>[
    accent,
    Color(0x73EFE9DE),
    Color(0x59EFE9DE),
    Color(0x40EFE9DE),
    Color(0x26EFE9DE),
    Color(0x1AEFE9DE),
  ];
}
