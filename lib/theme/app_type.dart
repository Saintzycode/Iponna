import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// One type scale for every screen: DM Sans for the interface,
/// JetBrains Mono for figures and metadata.
abstract final class AppType {
  static TextStyle get title => GoogleFonts.dmSans(
        fontSize: 22,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: AppColors.text,
      );

  static TextStyle get section => GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.text,
      );

  static TextStyle get navLabel => GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get rowTitle => GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.text,
      );

  static TextStyle get body => GoogleFonts.dmSans(
        fontSize: 13,
        height: 1.5,
        color: AppColors.text,
      );

  static TextStyle get meta => GoogleFonts.jetBrainsMono(
        fontSize: 11,
        height: 1.4,
        color: AppColors.muted,
      );

  static TextStyle get value => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        height: 1.4,
        color: AppColors.secondary,
      );

  static TextStyle get rowAmount => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        color: AppColors.text,
      );

  static TextStyle get figure => GoogleFonts.jetBrainsMono(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: AppColors.text,
      );

  static TextStyle get heroFigure => GoogleFonts.jetBrainsMono(
        fontSize: 30,
        fontWeight: FontWeight.w500,
        height: 1.15,
        color: AppColors.text,
      );

  static TextStyle get display => GoogleFonts.jetBrainsMono(
        fontSize: 40,
        fontWeight: FontWeight.w500,
        height: 1.1,
        color: AppColors.text,
      );
}
