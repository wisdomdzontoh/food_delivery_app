/*
 * orders_repository.dart - contract for placing, reading and following
 * orders.
 **/
import 'package:food_delivery_app/features/cart/domain/cart_item.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';

/*
 * OrdersRepository - throws AppException subclasses on failure.
 **/
abstract interface class OrdersRepository {
  Future<List<Order>> fetchOrders();

  Future<Order> fetchOrder(String id);

  /*
   * watchOrders / watchOrder - emit again whenever the server changes
   * an order (status, tracking step...).
   **/
  Stream<List<Order>> watchOrders();

  Stream<Order> watchOrder(String id);

  /*
   * placeOrder - pays and creates the order in one server call.
   * [expectedTotalCents] is what the user saw; the server refuses if
   * prices changed. [cardId] is required for card methods.
   **/
  Future<Order> placeOrder({
    required List<CartItem> items,
    required int expectedTotalCents,
    required Address address,
    required PaymentMethodType method,
    String? cardId,
  });

  Future<Order> cancelOrder(String id);
}
