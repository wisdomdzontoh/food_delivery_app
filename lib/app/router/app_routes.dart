/*
 * app_routes.dart - names of every screen route in the app.
 * Navigating by constant (not raw string) catches typos at compile time.
 **/

/*
 * AppRoutes - route path constants, in the Figma flow order.
 **/
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String locationAccess = '/location-access';
}
