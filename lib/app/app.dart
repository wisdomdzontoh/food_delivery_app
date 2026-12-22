/*
 * app.dart - the root widget of the application.
 * Applies the app theme and shows the first screen.
 * Routing will be added here in a later lesson.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/dev/theme_preview_screen.dart';
import 'package:food_delivery_app/core/theme/app_theme.dart';

/*
 * FoodApp - stateless root widget wrapping every screen in MaterialApp.
 **/
class FoodApp extends StatelessWidget {
  const FoodApp({super.key});

  /*
   * build - configures MaterialApp with our design-system theme.
   **/
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const ThemePreviewScreen(),
    );
  }
}