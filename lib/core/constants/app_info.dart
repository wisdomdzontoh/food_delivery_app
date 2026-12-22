/*
 * app_info.dart - app identity shown on Settings and legal pages.
 * Keep [version] in step with pubspec.yaml's version (package_info_plus
 * can read it at runtime later if we want it automatic).
 **/

/*
 * AppInfo - plain constants.
 **/
abstract final class AppInfo {
  static const String name = 'Food Delivery App';
  static const String version = '1.0.0 (1)';
  static const String supportEmail = 'support@fooddelivery.example';
  static const String supportPhone = '+1 202 555 0100';
}
