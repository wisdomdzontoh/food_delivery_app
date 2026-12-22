/*
 * cart_item.dart - one line in the cart: a dish, a size, a quantity.
 **/
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';

/*
 * CartItem - immutable; the controller replaces items via copyWith.
 * [key] makes "same dish, same size" one line instead of two.
 **/
class CartItem {
  const CartItem({required this.food, required this.quantity, this.size});

  final FoodItem food;
  final FoodSize? size;
  final int quantity;

  String get key => '${food.id}#${size?.inches ?? 0}';

  int get unitPriceCents => food.priceFor(size);

  int get lineTotalCents => unitPriceCents * quantity;

  /*
   * copyWith - only quantity changes after an item is added.
   **/
  CartItem copyWith({int? quantity}) =>
      CartItem(food: food, size: size, quantity: quantity ?? this.quantity);
}

/*
 * CartTotals - money summary shown under "Total" and in the breakdown.
 **/
class CartTotals {
  const CartTotals({required this.subtotalCents, required this.deliveryCents});

  final int subtotalCents;
  final int deliveryCents;

  int get totalCents => subtotalCents + deliveryCents;
}
