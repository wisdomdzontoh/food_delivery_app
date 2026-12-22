/*
 * app_router.dart - maps route names to screens.
 * Uses Flutter's built-in Navigator (no package): MaterialApp calls
 * onGenerateRoute whenever code calls Navigator.pushNamed(name).
 * go_router can replace this later if we need deep links or guards.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/dev/placeholder_screen.dart';
import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/verification_screen.dart';
import 'package:food_delivery_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/presentation/screens/all_categories_screen.dart';
import 'package:food_delivery_app/features/catalog/presentation/screens/category_screen.dart';
import 'package:food_delivery_app/features/catalog/presentation/screens/favourites_screen.dart';
import 'package:food_delivery_app/features/catalog/presentation/screens/food_details_screen.dart';
import 'package:food_delivery_app/features/catalog/presentation/screens/restaurant_screen.dart';
import 'package:food_delivery_app/features/checkout/presentation/screens/add_card_screen.dart';
import 'package:food_delivery_app/features/checkout/presentation/screens/payment_methods_screen.dart';
import 'package:food_delivery_app/features/checkout/presentation/screens/payment_screen.dart';
import 'package:food_delivery_app/features/checkout/presentation/screens/payment_success_screen.dart';
import 'package:food_delivery_app/features/home/presentation/screens/home_screen.dart';
import 'package:food_delivery_app/features/location/presentation/screens/location_access_screen.dart';
import 'package:food_delivery_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:food_delivery_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/orders/presentation/screens/courier_call_screen.dart';
import 'package:food_delivery_app/features/orders/presentation/screens/courier_chat_screen.dart';
import 'package:food_delivery_app/features/orders/presentation/screens/my_orders_screen.dart';
import 'package:food_delivery_app/features/orders/presentation/screens/tracking_screen.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';
import 'package:food_delivery_app/features/profile/presentation/screens/add_address_screen.dart';
import 'package:food_delivery_app/features/profile/presentation/screens/addresses_screen.dart';
import 'package:food_delivery_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:food_delivery_app/features/profile/presentation/screens/personal_info_screen.dart';
import 'package:food_delivery_app/features/profile/presentation/screens/profile_menu_screen.dart';
import 'package:food_delivery_app/features/reviews/presentation/screens/reviews_screen.dart';
import 'package:food_delivery_app/features/search/presentation/screens/search_screen.dart';
import 'package:food_delivery_app/features/settings/domain/legal_document.dart';
import 'package:food_delivery_app/features/settings/presentation/screens/legal_screen.dart';
import 'package:food_delivery_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:food_delivery_app/features/splash/presentation/screens/splash_screen.dart';
import 'package:food_delivery_app/features/support/presentation/screens/faq_screen.dart';

/*
 * AppRouter - the single place that knows which widget each route shows.
 **/
abstract final class AppRouter {
  /*
   * onGenerateRoute - builds a page route for [settings.name].
   * Each case may add a `when` guard: routes needing arguments only
   * match when the arguments have the right type; otherwise the `_`
   * fallback shows instead of crashing.
   **/
  static Route<void> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget screen = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.onboarding => const OnboardingScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.signUp => const SignUpScreen(),
      AppRoutes.forgotPassword => const ForgotPasswordScreen(),
      AppRoutes.verification when args is String =>
        VerificationScreen(email: args),
      AppRoutes.resetPassword when args is ResetPasswordArgs =>
        ResetPasswordScreen(args: args),
      AppRoutes.locationAccess => const LocationAccessScreen(),
      AppRoutes.home => const HomeScreen(),
      AppRoutes.search => const SearchScreen(),
      AppRoutes.categories => const AllCategoriesScreen(),
      AppRoutes.category => CategoryScreen(
        categoryId: args is String ? args : FoodCategory.allId,
      ),
      AppRoutes.restaurant when args is String =>
        RestaurantScreen(restaurantId: args),
      AppRoutes.foodDetails when args is String =>
        FoodDetailsScreen(foodId: args),
      AppRoutes.favourites => const FavouritesScreen(),
      AppRoutes.cart => const CartScreen(),
      AppRoutes.payment => const PaymentScreen(),
      AppRoutes.addCard => AddCardScreen(
        purpose: args is AddCardPurpose ? args : AddCardPurpose.checkout,
      ),
      AppRoutes.paymentMethods => const PaymentMethodsScreen(),
      AppRoutes.notifications => const NotificationsScreen(),
      AppRoutes.faqs => const FaqScreen(),
      AppRoutes.reviews => const ReviewsScreen(),
      AppRoutes.settings => const SettingsScreen(),
      AppRoutes.legal when args is LegalDocument =>
        LegalScreen(document: args),
      AppRoutes.paymentSuccess when args is String =>
        PaymentSuccessScreen(orderId: args),
      AppRoutes.tracking when args is String =>
        TrackingScreen(orderId: args),
      AppRoutes.courierCall when args is Courier =>
        CourierCallScreen(courier: args),
      AppRoutes.courierChat when args is CourierChatArgs =>
        CourierChatScreen(orderId: args.orderId, courier: args.courier),
      AppRoutes.orders => const MyOrdersScreen(),
      AppRoutes.profile => const ProfileMenuScreen(),
      AppRoutes.personalInfo => const PersonalInfoScreen(),
      AppRoutes.editProfile => const EditProfileScreen(),
      AppRoutes.addresses => const AddressesScreen(),
      AppRoutes.addAddress => AddAddressScreen(
        initial: args is Address ? args : null,
      ),
      _ => PlaceholderScreen(routeName: settings.name ?? 'unknown'),
    };

    return MaterialPageRoute<void>(
      builder: (_) => screen,
      settings: settings,
    );
  }
}
