/*
 * app_colors.dart - every colour in the app, taken from the Figma design.
 * Screens must use these names and never hard-code hex values.
 **/
import 'package:flutter/painting.dart';

/*
 * AppColors - the colour palette (design tokens) of the Food app.
 * Grouped by role: brand, dark tones, text, surfaces and feedback.
 **/
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFFF7622);
  static const Color primaryLight = Color(0xFFFFD27C);
  static const Color primaryPale = Color(0xFFFFE1CE); // inactive page dots

  // Dark tones
  static const Color dark = Color(0xFF121223);
  static const Color darkNavy = Color(0xFF181C2E);

  // Text
  static const Color textPrimary = Color(0xFF181C2E);
  static const Color textHeading = Color(0xFF32343E);
  static const Color textBody = Color(0xFF646982);
  static const Color textMuted = Color(0xFF7E8A97);
  static const Color textHint = Color(0xFFA0A5BA);
  static const Color textOnDark = Color(0xD9FFFFFF); // white at 85%

  // Surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF0F5FA);
  static const Color searchFill = Color(0xFFF6F6F6);
  static const Color iconButtonFill = Color(0xFFECF0F4);
  static const Color border = Color(0xFFE3EBF2);
  static const Color placeholder = Color(0xFF98A8B8);
  static const Color iconMuted = Color(0xFFB4B9CA);
  static const Color shadow = Color(0x1F121223); // dark at 12%

  // Feedback (not in Figma; needed for validation and errors)
  static const Color error = Color(0xFFE5484D);
}
