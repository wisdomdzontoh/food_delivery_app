/*
 * login_screen_test.dart - behaviour tests for LoginScreen:
 * validation, a successful sign in, and a rejected sign in.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_router.dart';
import 'package:food_delivery_app/core/theme/app_theme.dart';
import 'package:food_delivery_app/features/auth/data/demo_auth_repository.dart';
import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';

import '../../helpers/fakes.dart';
import '../../helpers/test_view.dart';

/*
 * _pumpLogin - mounts LoginScreen with a fake auth repository.
 **/
Future<void> _pumpLogin(WidgetTester tester, FakeAuthRepository auth) {
  usePhoneSize(tester);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const LoginScreen(),
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    ),
  );
}

/*
 * _fillAndSubmit - types credentials and taps LOG IN.
 * Fields are found by type in order: email first, password second.
 **/
Future<void> _fillAndSubmit(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  await tester.tap(find.text('LOG IN'));
  await tester.pumpAndSettle();
}

/*
 * main - registers the login tests.
 **/
void main() {
  testWidgets('empty submit shows validation errors', (tester) async {
    final auth = FakeAuthRepository();
    await _pumpLogin(tester, auth);

    await tester.tap(find.text('LOG IN'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(auth.lastEmail, isNull);
  });

  testWidgets('valid credentials sign in and move on', (tester) async {
    final auth = FakeAuthRepository();
    await _pumpLogin(tester, auth);

    await _fillAndSubmit(
      tester,
      email: ' user@example.com ',
      password: 'password123',
    );

    expect(auth.lastEmail, 'user@example.com');
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Coming soon: /location-access'), findsOneWidget);
  });

  testWidgets('rejected credentials show the error', (tester) async {
    final auth = FakeAuthRepository(
      error: const AuthException('Incorrect email or password'),
    );
    await _pumpLogin(tester, auth);

    await _fillAndSubmit(
      tester,
      email: 'user@example.com',
      password: 'password123',
    );

    expect(find.text('Incorrect email or password'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
