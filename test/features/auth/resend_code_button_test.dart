/*
 * resend_code_button_test.dart - the countdown and resend behaviour.
 **/
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/features/auth/presentation/widgets/resend_code_button.dart';

/*
 * main - registers the resend tests.
 **/
void main() {
  testWidgets('counts down, then resends and restarts', (tester) async {
    var resends = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ResendCodeButton(
            cooldown: const Duration(seconds: 3),
            onResend: () async {
              resends++;
              return true;
            },
          ),
        ),
      ),
    );

    // findRichText: the label is a Text.rich with two spans.
    expect(find.text('Resend in 3s', findRichText: true), findsOneWidget);

    await tester.tap(find.byType(TextButton));
    expect(resends, 0); // disabled while counting

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Resend', findRichText: true), findsOneWidget);

    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(resends, 1);
    expect(find.text('Resend in 3s', findRichText: true), findsOneWidget);
  });
}
