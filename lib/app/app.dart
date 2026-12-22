/*
 * app.dart - the root widget of the application.
 * Applies the app theme and hands navigation to AppRouter.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_router.dart';
import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/theme/app_theme.dart';

/*
 * FoodApp - stateless root widget wrapping every screen in MaterialApp.
 **/
class FoodApp extends StatelessWidget {
  const FoodApp({super.key});

  /*
   * build - initialRoute is the first route pushed; onGenerateRoute
   * builds every named route (see AppRouter).
   **/
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
