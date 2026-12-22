/*
 * login_screen_test.dart - behaviour tests for LoginScreen:
 * validation, a successful sign in, a rejected sign in, and links.
 **/
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/widgets/app_back_button.dart';
import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_screen.dart';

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
    await pumpScreen(tester, const LoginScreen(), auth: auth);

    await tester.tap(find.text('LOG IN'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('valid credentials sign in and move on', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const LoginScreen(), auth: auth);

    await _fillAndSubmit(
      tester,
      email: ' user@example.com ',
      password: 'password123',
    );

    expect(auth.lastEmail, 'user@example.com');
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('ACCESS LOCATION'), findsOneWidget);
  });

  testWidgets('rejected credentials show the error', (tester) async {
    final auth = FakeAuthRepository(
      signInError: const AuthException('Incorrect email or password'),
    );
    await pumpScreen(tester, const LoginScreen(), auth: auth);

    await _fillAndSubmit(
      tester,
      email: 'user@example.com',
      password: 'password123',
    );

    expect(find.text('Incorrect email or password'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('links open Sign Up and Forgot Password', (tester) async {
    await pumpScreen(tester, const LoginScreen());

    await tester.tap(find.text('SIGN UP'));
    await tester.pumpAndSettle();
    expect(find.text('Please sign up to get started'), findsOneWidget);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot Password'));
    await tester.pumpAndSettle();
    expect(find.text('SEND CODE'), findsOneWidget);
  });
}
