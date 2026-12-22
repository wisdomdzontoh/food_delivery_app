/*
 * widget_test.dart - smoke test for the root widget.
 * Verifies FoodApp builds and shows the theme preview screen.
 **/
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/app/app.dart';

/*
 * main - registers the tests in this file with the test runner.
 **/
void main() {
  testWidgets('FoodApp renders the theme preview', (tester) async {
    await tester.pumpWidget(const FoodApp());
    expect(find.text('Food Delivery App'), findsOneWidget);
  });
}
