/*
 * orders_repository.dart - contract for placing and reading orders.
 **/
import 'package:food_delivery_app/features/cart/domain/cart_item.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';

/*
 * OrdersRepository - throws AppException subclasses on failure.
 **/
abstract interface class OrdersRepository {
  Future<List<Order>> fetchOrders();

  Future<Order> fetchOrder(String id);

  Future<Order> placeOrder({
    required List<CartItem> items,
    required int totalCents,
    required Address address,
  });

  Future<Order> cancelOrder(String id);
}
