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
  static const String verification = '/verification'; // args: String email
  static const String resetPassword = '/reset-password'; // ResetPasswordArgs
  static const String locationAccess = '/location-access';
  static const String home = '/home';
  static const String search = '/search';
  static const String categories = '/categories';
  static const String category = '/category'; // args: String categoryId
  static const String restaurant = '/restaurant'; // args: String id
  static const String foodDetails = '/food'; // args: String foodId
  static const String cart = '/cart';
  static const String payment = '/payment';
  static const String addCard = '/add-card';
  static const String paymentSuccess = '/payment-success'; // String orderId
  static const String tracking = '/tracking'; // args: String orderId
  static const String courierCall = '/courier-call'; // args: Courier
  static const String courierChat = '/courier-chat'; // args: Courier
  static const String orders = '/orders';
  static const String favourites = '/favourites';
  static const String notifications = '/notifications';
  static const String faqs = '/faqs';
  static const String reviews = '/reviews';
  static const String settings = '/settings';
  static const String legal = '/legal'; // args: LegalDocument
  static const String paymentMethods = '/payment-methods';
  static const String profile = '/profile';
  static const String personalInfo = '/personal-info';
  static const String editProfile = '/edit-profile';
  static const String addresses = '/addresses';
  static const String addAddress = '/add-address'; // args: Address? (edit)
}
