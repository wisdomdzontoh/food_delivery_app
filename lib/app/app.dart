/*
 * app.dart - the root widget of the application.
 * Applies the app theme, hands navigation to AppRouter, and reacts to
 * app-wide auth events (the password-reset email link).
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_router.dart';
import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/theme/app_theme.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/reset_password_screen.dart';

/*
 * FoodApp - root widget wrapping every screen in MaterialApp.
 **/
class FoodApp extends ConsumerStatefulWidget {
  const FoodApp({super.key});

  @override
  ConsumerState<FoodApp> createState() => _FoodAppState();
}

class _FoodAppState extends ConsumerState<FoodApp> {
  // Lets us navigate from outside any screen's context.
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<void>? _recoveries;

  /*
   * initState - when the reset link opens the app, supabase_flutter
   * starts a recovery session and we show Reset Password on top of
   * whatever is open (the splash is removed so it can't redirect).
   **/
  @override
  void initState() {
    super.initState();
    _recoveries = ref
        .read(authRepositoryProvider)
        .passwordRecoveries
        .listen((_) => _openResetPassword());
  }

  void _openResetPassword() {
    // On a cold start the navigator may not exist yet: wait a frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.resetPassword,
        (route) => route.settings.name == AppRoutes.login,
        arguments: const ResetPasswordArgs(email: ''),
      );
    });
  }

  @override
  void dispose() {
    _recoveries?.cancel();
    super.dispose();
  }

  /*
   * build - initialRoute is the first route pushed; onGenerateRoute
   * builds every named route (see AppRouter).
   **/
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Food Delivery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
