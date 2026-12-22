/*
 * onboarding_screen_test.dart - behaviour tests for OnboardingScreen:
 * paging with NEXT, the last-page state, and finishing via Skip.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_router.dart';
import 'package:food_delivery_app/core/theme/app_theme.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:food_delivery_app/features/onboarding/data/prefs_onboarding_repository.dart';
import 'package:food_delivery_app/features/onboarding/presentation/screens/onboarding_screen.dart';

import '../../helpers/fakes.dart';
import '../../helpers/test_view.dart';

/*
 * _pumpOnboarding - mounts the screen in a themed MaterialApp with a
 * fake repository, so navigation and Theme.of(context) work.
 **/
Future<void> _pumpOnboarding(
  WidgetTester tester,
  FakeOnboardingRepository repository,
) {
  usePhoneSize(tester);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [onboardingRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const OnboardingScreen(),
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    ),
  );
}

/*
 * main - registers the onboarding tests.
 **/
void main() {
  testWidgets('first page shows title, NEXT and Skip', (tester) async {
    await _pumpOnboarding(tester, FakeOnboardingRepository());

    expect(find.text('All your favorites'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('Skip').hitTestable(), findsOneWidget);
  });

  testWidgets('NEXT pages through to GET STARTED', (tester) async {
    await _pumpOnboarding(tester, FakeOnboardingRepository());

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Free delivery offers'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);
    // Skip is hidden but keeps its space, so it can't be tapped.
    expect(find.text('Skip').hitTestable(), findsNothing);
  });

  testWidgets('Skip saves completion and opens login', (tester) async {
    final repository = FakeOnboardingRepository();
    await _pumpOnboarding(tester, repository);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(repository.completed, isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
