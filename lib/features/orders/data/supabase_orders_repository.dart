/*
 * supabase_orders_repository.dart - orders via SQL functions
 * (place_order / cancel_order) and realtime updates.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/features/cart/domain/cart_item.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/orders/domain/orders_repository.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => SupabaseOrdersRepository(ref.watch(supabaseClientProvider)),
);

/*
 * SupabaseOrdersRepository - order rows embed restaurant, lines and
 * courier so one request builds a full Order.
 **/
class SupabaseOrdersRepository implements OrdersRepository {
  const SupabaseOrdersRepository(this._client);

  final SupabaseClient _client;

  static const String _columns =
      '*, restaurants(name, image_urls), order_items(name, quantity), '
      'couriers(name, phone, photo_url)';

  @override
  Future<List<Order>> fetchOrders() => supabaseGuard(() async {
    final rows = await _client
        .from('orders')
        .select(_columns)
        .order('placed_at', ascending: false)
        .limit(100);
    return rows.map(orderFromRow).toList();
  });

  @override
  Future<Order> fetchOrder(String id) => supabaseGuard(() async {
    final row = await _client
        .from('orders')
        .select(_columns)
        .eq('id', id)
        .maybeSingle();
    if (row == null) throw const AppException('We could not find that order.');
    return orderFromRow(row);
  });

  /*
   * watchOrders - realtime only says "something changed"; we then
   * refetch with joins (realtime rows carry no embedded tables).
   **/
  @override
  Stream<List<Order>> watchOrders() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return Stream.value(const []);
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .asyncMap((_) => fetchOrders());
  }

  @override
  Stream<Order> watchOrder(String id) => _client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('id', id)
      .asyncMap((_) => fetchOrder(id));

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required int expectedTotalCents,
    required Address address,
    required PaymentMethodType method,
    String? cardId,
  }) => supabaseGuard(() async {
    final id = await _client.rpc<String>(
      'place_order',
      params: {
        'p_items': [
          for (final i in items)
            {
              'food_id': i.food.id,
              'size_inches': i.size?.inches,
              'quantity': i.quantity,
            },
        ],
        'p_address_id': address.id,
        'p_payment_method': method.name,
        'p_card_id': cardId,
        'p_expected_total_cents': expectedTotalCents,
      },
    );
    return fetchOrder(id);
  });

  @override
  Future<Order> cancelOrder(String id) => supabaseGuard(() async {
    await _client.rpc<void>('cancel_order', params: {'p_order_id': id});
    return fetchOrder(id);
  });

  /*
   * orderFromRow - JSON row (with embeds) -> Order.
   **/
  static Order orderFromRow(Map<String, dynamic> row) {
    final restaurant = row['restaurants'] as Map<String, dynamic>? ?? const {};
    final courier = row['couriers'] as Map<String, dynamic>?;
    final images = restaurant['image_urls'] as List? ?? const [];
    final etaAt = DateTime.parse(row['eta_at'] as String);
    final minutesLeft = (etaAt.difference(DateTime.now()).inSeconds / 60).ceil();
    return Order(
      id: row['id'] as String,
      restaurantId: row['restaurant_id'] as String,
      restaurantName: restaurant['name'] as String? ?? '',
      imageUrl: images.isEmpty ? '' : images.first as String,
      category: row['category'] as String,
      lines: [
        for (final l in row['order_items'] as List? ?? const [])
          OrderLine(
            name: (l as Map<String, dynamic>)['name'] as String,
            quantity: l['quantity'] as int,
          ),
      ],
      totalCents: row['total_cents'] as int,
      placedAt: DateTime.parse(row['placed_at'] as String).toLocal(),
      status: OrderStatus.values.byName(row['status'] as String),
      step: TrackingStep.values.byName(row['step'] as String),
      etaMinutes: minutesLeft < 0 ? 0 : minutesLeft,
      courier: courier == null
          ? null
          : Courier(
              name: courier['name'] as String,
              phone: courier['phone'] as String,
              photoUrl: courier['photo_url'] as String,
            ),
      route: [
        for (final p in row['route'] as List? ?? const [])
          (
            lat: ((p as Map<String, dynamic>)['lat'] as num).toDouble(),
            lng: (p['lng'] as num).toDouble(),
          ),
      ],
    );
  }
}
