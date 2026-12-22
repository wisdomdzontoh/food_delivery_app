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
  static const Color primaryDisabled = Color(0x66FF7622); // primary at 40%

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
  static const Color cardShadow = Color(0x2696969A); // chips and cards
  static const Color pillShadow = Color(0xFFEFE6E1); // selected category
  static const Color divider = Color(0xFFEBEBEB);
  static const Color overlay = Color(0x99121223); // behind dialogs

  // Feedback (not in Figma; needed for validation and errors)
  static const Color error = Color(0xFFE5484D);
  static const Color success = Color(0xFF059C6A);
  static const Color callEnd = Color(0xFFF0473E);
  static const Color transparent = Color(0x00000000);

  // Payment brands (their logos must keep official colours)
  static const Color visaBlue = Color(0xFF1A1F71);
  static const Color mastercardRed = Color(0xFFEB001B);
  static const Color mastercardYellow = Color(0xFFF79E1B);
  static const Color paypalBlue = Color(0xFF003087);
  static const Color paypalLightBlue = Color(0xFF009CDE);

  // Menu row accents (Profile screen icons)
  static const Color accentOrange = Color(0xFFFB6F3D);
  static const Color accentIndigo = Color(0xFF413DFB);
  static const Color accentBlue = Color(0xFF369BFF);
  static const Color accentGold = Color(0xFFFFAA2A);
  static const Color accentTeal = Color(0xFF2AE1E1);
  static const Color accentRed = Color(0xFFFB4A59);

  // Offer popup gradient
  static const Color offerStart = Color(0xFFE76F00);
  static const Color offerEnd = Color(0xFFFFEB34);
}
