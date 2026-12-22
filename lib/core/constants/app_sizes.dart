/*
 * app_sizes.dart - spacing, component sizes and corner radii.
 * Values follow the Figma design's 375 px wide frames.
 **/

/*
 * AppSizes - layout constants shared across all screens.
 **/
abstract final class AppSizes {
  // Spacing scale
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  // Page layout
  static const double screenPadding = 24;

  // Components
  static const double buttonHeight = 62;
  static const double inputHeight = 62;
  static const double iconButton = 45;

  // Corner radii
  static const double radiusSm = 10;
  static const double radiusMd = 12;
  static const double radiusLg = 15;
  static const double radiusSheet = 24;
  static const double radiusPill = 50;
}