/*
 * app.dart - the root widget of the application.
 * Applies the app theme, hands navigation to AppRouter, and reacts to
 * app-wide auth events (email links for password reset and sign-up
 * confirmation).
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
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final List<StreamSubscription<void>> _subscriptions = [];

  /*
   * initState - when the reset link opens the app, supabase_flutter
   * starts a recovery session and we show Reset Password on top of
   * whatever is open (the splash is removed so it can't redirect).
   * The sign-up confirmation link signs the user in: continue the
   * sign-up flow (Location Access), as if sign-up had logged in.
   **/
  @override
  void initState() {
    super.initState();
    final auth = ref.read(authRepositoryProvider);
    _subscriptions.addAll([
      auth.passwordRecoveries.listen(
        (_) => _navigate(
          AppRoutes.resetPassword,
          keepLogin: true,
          arguments: const ResetPasswordArgs(email: ''),
        ),
      ),
      auth.emailConfirmations.listen((_) {
        _navigate(AppRoutes.locationAccess);
        _messengerKey.currentState?.showSnackBar(
          const SnackBar(content: Text('Email confirmed. Welcome!')),
        );
      }),
    ]);
  }

  /*
   * _navigate - after a frame: on a cold start the navigator may not
   * exist yet.
   **/
  void _navigate(String route, {bool keepLogin = false, Object? arguments}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        route,
        (r) => keepLogin && r.settings.name == AppRoutes.login,
        arguments: arguments,
      );
    });
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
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
      scaffoldMessengerKey: _messengerKey,
      title: 'Food Delivery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
