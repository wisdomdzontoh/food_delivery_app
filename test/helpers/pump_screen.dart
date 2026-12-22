/*
 * pump_screen.dart - mounts one screen the way the app would: phone
 * size, themed MaterialApp, real router, and provider overrides.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_router.dart';
import 'package:food_delivery_app/core/theme/app_theme.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';
import 'package:food_delivery_app/features/catalog/data/supabase_favourites_repository.dart';
import 'package:food_delivery_app/features/catalog/domain/favourites_repository.dart';

import 'fakes.dart';
import 'test_view.dart';

/*
 * pumpScreen - [screen] becomes the first route; pushes go through
 * AppRouter. [auth] replaces the Supabase auth backend; [overrides]
 * swaps any other provider (e.g. a zero-delay catalog). Providers
 * that would reach Supabase on their own get in-memory fakes here.
 **/
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  FakeAuthRepository? auth,
  List<Override> overrides = const [],
}) {
  usePhoneSize(tester);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          auth ?? FakeAuthRepository(),
        ),
        favouritesRepositoryProvider.overrideWithValue(
          MemoryFavouritesRepository(),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: screen,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    ),
  );
}
