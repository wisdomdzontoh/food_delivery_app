/*
 * widget_test.dart - smoke tests for the root widget and first flow:
 * splash routes to onboarding on first launch, to login afterwards.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/app/app.dart';
import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:food_delivery_app/features/onboarding/data/prefs_onboarding_repository.dart';
import 'package:food_delivery_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:food_delivery_app/features/splash/presentation/screens/splash_screen.dart';

import 'helpers/fakes.dart';
import 'helpers/test_view.dart';

/*
 * _pumpApp - mounts FoodApp with a fake onboarding repository.
 **/
Future<void> _pumpApp(WidgetTester tester, {required bool onboarded}) {
  usePhoneSize(tester);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(
          FakeOnboardingRepository(completed: onboarded),
        ),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
      child: const FoodApp(),
    ),
  );
}

/*
 * main - registers the tests in this file with the test runner.
 **/
void main() {
  testWidgets('first launch: splash then onboarding', (tester) async {
    await _pumpApp(tester, onboarded: false);
    expect(find.byType(SplashScreen), findsOneWidget);

    // Tests use a fake clock: pump(duration) advances it so timers fire.
    await tester.pump(AppDurations.splashTotal);
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('returning user: splash then login', (tester) async {
    await _pumpApp(tester, onboarded: true);

    await tester.pump(AppDurations.splashTotal);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
