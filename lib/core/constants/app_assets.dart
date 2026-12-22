/*
 * app_assets.dart - paths to every bundled image and SVG.
 * A typo in a string path only fails at runtime; a typo in a
 * constant name fails at compile time, so screens use these.
 **/

/*
 * AppAssets - asset path constants (folders declared in pubspec.yaml).
 **/
abstract final class AppAssets {
  static const String _images = 'assets/images';
  static const String _onboarding = '$_images/onboarding';
  static const String _icons = 'assets/icons';

  // Brand and decorations (SVG, from Figma)
  static const String logo = '$_images/logo.svg';
  static const String splashSunburst = '$_images/splash_sunburst.svg';
  static const String authHeaderPattern = '$_images/auth_header_pattern.svg';

  // Onboarding photos (WebP, see CREDITS.md)
  static const String onboardingFavorites = '$_onboarding/favorites.webp';
  static const String onboardingBurger = '$_onboarding/burger.webp';
  static const String onboardingChef = '$_onboarding/chef.webp';
  static const String onboardingDelivery = '$_onboarding/delivery.webp';

  // Icons (SVG, from Figma)
  static const String iconBack = '$_icons/back.svg';
  static const String iconCaretUp = '$_icons/caret_up.svg';
  static const String iconChevronRight = '$_icons/chevron_right.svg';
  static const String iconClock = '$_icons/clock.svg';
  static const String iconDelivery = '$_icons/delivery.svg';
  static const String iconMapPin = '$_icons/map_pin.svg';
  static const String iconMenu = '$_icons/menu.svg';
  static const String iconSearch = '$_icons/search.svg';
  static const String iconShoppingBag = '$_icons/shopping_bag.svg';
  static const String iconStar = '$_icons/star.svg';
  static const String iconEye = '$_icons/eye.svg';
  static const String iconEyeOff = '$_icons/eye_off.svg';
  static const String socialFacebook = '$_icons/social_facebook.svg';
  static const String socialTwitter = '$_icons/social_twitter.svg';
  static const String socialApple = '$_icons/social_apple.svg';
}
