/*
 * app_colors.dart - every colour in the app, taken from the Figma design.
 * Screens must use these names and never hard-code hex values.
 **/
import 'package:flutter/painting.dart';

/*
 * AppColors - the colour palette (design tokens) of the Food app.
 * Grouped by role: brand, dark tones, text and surfaces.
 **/
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFFF7622);
  static const Color primaryLight = Color(0xFFFFD27C);

  // Dark tones
  static const Color dark = Color(0xFF121223);
  static const Color darkNavy = Color(0xFF181C2E);

  // Text
  static const Color textPrimary = Color(0xFF181C2E);
  static const Color textHeading = Color(0xFF32343E);
  static const Color textBody = Color(0xFF646982);
  static const Color textMuted = Color(0xFF7E8A97);
  static const Color textHint = Color(0xFFA0A5BA);

  // Surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF0F5FA);
  static const Color searchFill = Color(0xFFF6F6F6);
  static const Color iconButtonFill = Color(0xFFECF0F4);
  static const Color border = Color(0xFFE3EBF2);
  static const Color placeholder = Color(0xFF98A8B8);
}