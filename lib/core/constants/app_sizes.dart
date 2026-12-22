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
  static const double xxl = 48;
  static const double xxxl = 64;

  // Page layout
  static const double screenPadding = 24;

  // Components
  static const double buttonHeight = 62;
  static const double inputHeight = 62;
  static const double inputPaddingH = 19; // Figma text inset
  static const double inputPaddingV = 22; // 14 px text + 2 x 22 ~= 62
  static const double iconButton = 45;
  static const double minTapTarget = 48; // accessibility minimum
  static const double socialButton = 62;
  static const double checkbox = 20;
  static const double checkboxBorder = 2;
  static const double logoWidth = 121;
  static const double progressStroke = 2.5;
  static const double progressSize = 22;

  // Page dots: inactive dots are circles, the active one stretches
  static const double dotSize = 10;
  static const double dotActiveWidth = 24;
  static const double dotSpacing = 12;

  // Onboarding artwork (4:5 portrait card + tilted back card)
  static const double onboardingImageMaxWidth = 280;
  static const double onboardingImageAspect = 4 / 5;
  static const double onboardingBackCardTilt = -0.06; // radians

  // Auth screens: height of the dark header above the white sheet
  static const double authHeaderHeight = 233;

  // Corner radii
  static const double radiusXs = 5;
  static const double radiusSm = 10;
  static const double radiusMd = 12;
  static const double radiusLg = 15;
  static const double radiusSheet = 24;
  static const double radiusPill = 50;
}
