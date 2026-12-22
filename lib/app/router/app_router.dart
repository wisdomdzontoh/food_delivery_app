/*
 * app_router.dart - maps route names to screens.
 * Uses Flutter's built-in Navigator (no package): MaterialApp calls
 * onGenerateRoute whenever code calls Navigator.pushNamed(name).
 * go_router can replace this later if we need deep links or guards.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/dev/placeholder_screen.dart';
import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:food_delivery_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:food_delivery_app/features/splash/presentation/screens/splash_screen.dart';

/*
 * AppRouter - the single place that knows which widget each route shows.
 **/
abstract final class AppRouter {
  /*
   * onGenerateRoute - builds a page route for [settings.name].
   * The switch expression returns a value per case; `_` is the fallback.
   **/
  static Route<void> onGenerateRoute(RouteSettings settings) {
    final Widget screen = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.onboarding => const OnboardingScreen(),
      AppRoutes.login => const LoginScreen(),
      _ => PlaceholderScreen(routeName: settings.name ?? 'unknown'),
    };

    return MaterialPageRoute<void>(
      builder: (_) => screen,
      settings: settings,
    );
  }
}
