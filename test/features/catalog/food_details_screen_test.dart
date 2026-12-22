/*
 * food_details_screen_test.dart - picking a size and quantity and
 * adding to the cart.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:food_delivery_app/features/catalog/data/demo_catalog_repository.dart';
import 'package:food_delivery_app/features/catalog/data/supabase_catalog_repository.dart';
import 'package:food_delivery_app/features/catalog/presentation/screens/food_details_screen.dart';

import '../../helpers/pump_screen.dart';

/*
 * main - the demo catalog with no delay is a ready-made fake.
 **/
void main() {
  testWidgets('size and quantity change the total and the cart', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const FoodDetailsScreen(foodId: 'pizza-calzone'),
      overrides: [
        catalogRepositoryProvider.overrideWithValue(
          DemoCatalogRepository(delay: Duration.zero),
        ),
      ],
    );
    await tester.pumpAndSettle();

    // Default size is the middle one (14"): $32 + $8.
    expect(find.text('Pizza Calzone European'), findsOneWidget);
    expect(find.text(r'$40'), findsOneWidget);

    final large = find.text('16\u201D');
    // The list builds lazily: scroll until the size row exists and
    // is on screen (test fonts are wider, so it sits further down).
    await tester.scrollUntilVisible(
      large,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(large);
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    expect(find.text(r'$92'), findsOneWidget); // ($32 + $14) x 2

    await tester.tap(find.text('ADD TO CART'));
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(FoodDetailsScreen)),
    );
    expect(container.read(cartCountProvider), 2);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
