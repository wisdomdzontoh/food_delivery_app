/*
 * sign_up_screen_test.dart - behaviour tests for SignUpScreen.
 **/
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';
import 'package:food_delivery_app/features/auth/domain/auth_repository.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/sign_up_screen.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_screen.dart';

/*
 * _fill - fills the four fields in order: name, email, password, confirm.
 **/
Future<void> _fill(
  WidgetTester tester, {
  String name = 'Jane Doe',
  String email = 'jane@example.com',
  String password = 'password123',
  String? confirm,
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), email);
  await tester.enterText(fields.at(2), password);
  await tester.enterText(fields.at(3), confirm ?? password);
  await tester.tap(find.text('SIGN UP'));
  await tester.pumpAndSettle();
}

/*
 * main - registers the sign-up tests.
 **/
void main() {
  testWidgets('mismatched passwords are rejected', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const SignUpScreen(), auth: auth);

    await _fill(tester, confirm: 'different123');

    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('valid details create the account', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const SignUpScreen(), auth: auth);

    await _fill(tester);

    expect(auth.calls, ['signUp']);
    expect(find.text('ACCESS LOCATION'), findsOneWidget);
  });

  testWidgets('email confirmation shows a dialog, then Log In', (
    tester,
  ) async {
    final auth = FakeAuthRepository(signUpOutcome: SignUpOutcome.confirmEmail);
    await pumpScreen(tester, const SignUpScreen(), auth: auth);

    await _fill(tester);

    expect(find.text('Confirm your email'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a taken email shows the server message', (tester) async {
    final auth = FakeAuthRepository(
      signUpError: const AuthException('An account already exists'),
    );
    await pumpScreen(tester, const SignUpScreen(), auth: auth);

    await _fill(tester);

    expect(find.text('An account already exists'), findsOneWidget);
    expect(find.byType(SignUpScreen), findsOneWidget);
  });
}
