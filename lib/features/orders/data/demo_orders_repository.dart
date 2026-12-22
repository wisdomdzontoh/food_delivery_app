/*
 * demo_orders_repository.dart - in-memory OrdersRepository seeded
 * with the Figma's sample orders (tests / offline UI work).
 **/

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/core/utils/image_urls.dart';
import 'package:food_delivery_app/features/cart/domain/cart_item.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/orders/domain/orders_repository.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';

/*
 * DemoOrdersRepository - newest orders first.
 **/
class DemoOrdersRepository implements OrdersRepository {
  DemoOrdersRepository({
    this.readDelay = AppDurations.demoReadDelay,
    this.writeDelay = AppDurations.demoNetworkDelay,
    DateTime? now,
  }) : _orders = _seed(now ?? DateTime.now());

  final Duration readDelay;
  final Duration writeDelay;
  List<Order> _orders;

  static final Courier _courier = Courier(
    name: 'Robert Fox',
    phone: '+1 202 555 0147',
    photoUrl: ImageUrls.unsplash(
      'photo-1784841399243-84f63b4f5e4a',
      width: 300,
    ),
  );

  // A street route in Manhattan (demo only; the API returns real ones).
  static const List<GeoPoint> _route = [
    (lat: 40.7580, lng: -73.9855),
    (lat: 40.7566, lng: -73.9822),
    (lat: 40.7545, lng: -73.9838),
    (lat: 40.7527, lng: -73.9796),
    (lat: 40.7506, lng: -73.9810),
    (lat: 40.7489, lng: -73.9771),
  ];

  /*
   * _seed - sample history relative to [now].
   **/
  static List<Order> _seed(DateTime now) {
    String img(String id) => ImageUrls.unsplash(id, width: 300);
    return [
      Order(
        id: '162432',
        restaurantId: 'uttora',
        restaurantName: 'Uttora Coffee House',
        imageUrl: img('photo-1740162390227-0d945bc3407d'),
        category: 'Food',
        lines: const [
          OrderLine(name: 'Pizza Calzone', quantity: 2),
          OrderLine(name: 'Garlic Bread', quantity: 1),
        ],
        totalCents: 3525,
        placedAt: now.subtract(const Duration(minutes: 12)),
        status: OrderStatus.ongoing,
        step: TrackingStep.preparing,
        courier: _courier,
        route: _route,
      ),
      Order(
        id: '242432',
        restaurantId: 'rose-garden',
        restaurantName: 'Rose Garden',
        imageUrl: img('photo-1619810816144-68dbc1f695e8'),
        category: 'Food',
        lines: const [
          OrderLine(name: 'Burger', quantity: 2),
          OrderLine(name: 'Sandwich', quantity: 4),
        ],
        totalCents: 4015,
        placedAt: now.subtract(const Duration(hours: 3)),
        status: OrderStatus.completed,
        step: TrackingStep.arriving,
        courier: _courier,
      ),
      Order(
        id: '240112',
        restaurantId: 'cafenio',
        restaurantName: 'Cafenio Coffee Club',
        imageUrl: img('photo-1749922217403-412f69429dc5'),
        category: 'Drink',
        lines: const [OrderLine(name: 'Iced Latte', quantity: 1)],
        totalCents: 1020,
        placedAt: now.subtract(const Duration(days: 1)),
        status: OrderStatus.canceled,
      ),
      Order(
        id: '198820',
        restaurantId: 'sakura',
        restaurantName: 'Sakura Sushi Bar',
        imageUrl: img('photo-1563612116625-3012372fccce'),
        category: 'Food',
        lines: const [OrderLine(name: 'Salmon Nigiri Set', quantity: 1)],
        totalCents: 4800,
        placedAt: now.subtract(const Duration(days: 3)),
        status: OrderStatus.completed,
        step: TrackingStep.arriving,
        courier: _courier,
      ),
    ];
  }

  @override
  Future<List<Order>> fetchOrders() async {
    await Future<void>.delayed(readDelay);
    return _orders;
  }

  @override
  Future<Order> fetchOrder(String id) async {
    await Future<void>.delayed(readDelay);
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    throw const AppException('We could not find that order.');
  }

  @override
  Stream<List<Order>> watchOrders() => Stream.fromFuture(fetchOrders());

  @override
  Stream<Order> watchOrder(String id) => Stream.fromFuture(fetchOrder(id));

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required int expectedTotalCents,
    required Address address,
    required PaymentMethodType method,
    String? cardId,
  }) async {
    await Future<void>.delayed(writeDelay);
    if (items.isEmpty) throw const AppException('Your cart is empty.');
    final first = items.first.food;
    final order = Order(
      id: (DateTime.now().millisecondsSinceEpoch % 1000000)
          .toString()
          .padLeft(6, '0'),
      restaurantId: first.restaurantId,
      restaurantName: first.restaurantName,
      imageUrl: first.imageUrl,
      category: 'Food',
      lines: [
        for (final i in items)
          OrderLine(name: i.food.name, quantity: i.quantity),
      ],
      totalCents: expectedTotalCents,
      placedAt: DateTime.now(),
      status: OrderStatus.ongoing,
      courier: _courier,
      route: _route,
    );
    _orders = [order, ..._orders];
    return order;
  }

  @override
  Future<Order> cancelOrder(String id) async {
    await Future<void>.delayed(writeDelay);
    final order = await fetchOrder(id);
    if (order.status != OrderStatus.ongoing) {
      throw const AppException('This order can no longer be canceled.');
    }
    final canceled = order.copyWith(status: OrderStatus.canceled);
    _orders = [for (final o in _orders) o.id == id ? canceled : o];
    return canceled;
  }
}
