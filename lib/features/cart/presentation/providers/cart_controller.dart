/*
 * cart_controller.dart - the shopping cart, held in memory.
 * A Notifier (sync state) fits: cart edits are instant and local; the
 * server only sees the cart when the order is placed. Persisting it
 * across app restarts can be added later inside this class.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/cart/domain/cart_item.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';

/*
 * cartProvider - not autoDispose: the cart must survive navigation.
 **/
final cartProvider = NotifierProvider<CartController, List<CartItem>>(
  CartController.new,
);

/*
 * cartCountProvider - total units, for the badge on the cart button.
 * Derived providers recompute only when the cart changes.
 **/
final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, i) => sum + i.quantity),
);

/*
 * cartTotalsProvider - subtotal plus the highest delivery fee among
 * the restaurants in the cart.
 **/
final cartTotalsProvider = Provider<CartTotals>((ref) {
  final items = ref.watch(cartProvider);
  var delivery = 0;
  for (final item in items) {
    if (item.food.deliveryFeeCents > delivery) {
      delivery = item.food.deliveryFeeCents;
    }
  }
  return CartTotals(
    subtotalCents: items.fold(0, (sum, i) => sum + i.lineTotalCents),
    deliveryCents: delivery,
  );
});

/*
 * CartController - every method builds a new list (state is never
 * mutated in place) so watchers are notified.
 **/
class CartController extends Notifier<List<CartItem>> {
  static const int maxQuantity = 99;

  @override
  List<CartItem> build() => const [];

  /*
   * add - merges with an existing line for the same dish and size.
   **/
  void add(FoodItem food, {FoodSize? size, int quantity = 1}) {
    final incoming = CartItem(food: food, size: size, quantity: quantity);
    final index = state.indexWhere((i) => i.key == incoming.key);
    if (index == -1) {
      state = [...state, incoming];
      return;
    }
    final merged = (state[index].quantity + quantity).clamp(1, maxQuantity);
    setQuantity(incoming.key, merged);
  }

  /*
   * setQuantity - 0 or less removes the line.
   **/
  void setQuantity(String key, int quantity) {
    if (quantity <= 0) {
      remove(key);
      return;
    }
    state = [
      for (final i in state)
        i.key == key ? i.copyWith(quantity: quantity.clamp(1, maxQuantity)) : i,
    ];
  }

  /*
   * remove - drops one line.
   **/
  void remove(String key) {
    state = [for (final i in state) if (i.key != key) i];
  }

  /*
   * clear - after a successful order.
   **/
  void clear() => state = const [];
}
