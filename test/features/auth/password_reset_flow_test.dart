/*
 * password_reset_flow_test.dart - the three reset screens end to end:
 * Forgot Password -> Verification -> Reset Password -> back to Log In.
 **/
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/login_screen.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/verification_screen.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_screen.dart';

/*
 * main - registers the reset-flow tests.
 **/
void main() {
  testWidgets('full reset returns to login', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const LoginScreen(), auth: auth);

    // Log In -> Forgot Password
    await tester.tap(find.text('Forgot Password'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'jane@example.com');
    await tester.tap(find.text('SEND CODE'));
    await tester.pumpAndSettle();

    // Verification shows the email; a full code submits by itself
    expect(find.text('jane@example.com'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();

    // Reset Password
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'newpassword1');
    await tester.enterText(fields.at(1), 'newpassword1');
    await tester.tap(find.text('SAVE PASSWORD'));
    await tester.pumpAndSettle();

    expect(auth.calls, ['sendCode', 'verify', 'reset']);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Password updated. Please log in.'), findsOneWidget);
  });

  testWidgets('wrong code shows error and clears the boxes', (tester) async {
    final auth = FakeAuthRepository(
      verifyError: const AuthException('That code is incorrect'),
    );
    await pumpScreen(
      tester,
      const VerificationScreen(email: 'jane@example.com'),
      auth: auth,
    );

    await tester.enterText(find.byType(TextField), '999999');
    await tester.pumpAndSettle();

    expect(find.text('That code is incorrect'), findsOneWidget);
    expect(find.text('9'), findsNothing);
    expect(find.byType(VerificationScreen), findsOneWidget);
  });

  testWidgets('VERIFY stays disabled until the code is complete',
      (tester) async {
    await pumpScreen(
      tester,
      const VerificationScreen(email: 'jane@example.com'),
    );

    await tester.enterText(find.byType(TextField), '12');
    await tester.pump();

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });
}
