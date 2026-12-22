/*
 * cart_controller_test.dart - cart rules without any widgets.
 * ProviderContainer runs providers in plain Dart tests.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';

const _pizza = FoodItem(
  id: 'pizza',
  name: 'Pizza',
  restaurantId: 'r1',
  restaurantName: 'R1',
  categoryId: 'pizza',
  description: '',
  imageUrl: '',
  priceCents: 1000,
  rating: 4.5,
  deliveryMinutes: 20,
  deliveryFeeCents: 300,
  sizes: [FoodSize(10), FoodSize(14, extraCents: 500)],
);

/*
 * main - a fresh container per test keeps tests independent.
 **/
void main() {
  late ProviderContainer container;
  late CartController cart;

  setUp(() {
    container = ProviderContainer();
    cart = container.read(cartProvider.notifier);
  });

  tearDown(() => container.dispose());

  test('same dish and size merges into one line', () {
    cart.add(_pizza, size: _pizza.sizes.first);
    cart.add(_pizza, size: _pizza.sizes.first, quantity: 2);

    expect(container.read(cartProvider), hasLength(1));
    expect(container.read(cartCountProvider), 3);
  });

  test('a different size is a separate line with its own price', () {
    cart.add(_pizza, size: _pizza.sizes.first);
    cart.add(_pizza, size: _pizza.sizes.last);

    final totals = container.read(cartTotalsProvider);
    expect(container.read(cartProvider), hasLength(2));
    expect(totals.subtotalCents, 1000 + 1500);
    expect(totals.deliveryCents, 300);
    expect(totals.totalCents, 2800);
  });

  test('quantity 0 removes the line; clear empties the cart', () {
    cart.add(_pizza);
    final key = container.read(cartProvider).single.key;
    cart.setQuantity(key, 0);
    expect(container.read(cartProvider), isEmpty);

    cart.add(_pizza);
    cart.clear();
    expect(container.read(cartCountProvider), 0);
  });
}
