/*
 * orders_providers.dart - live order list, live single order, cancel.
 * StreamProviders: when the server advances an order (pg_cron today,
 * the courier app later) My Orders and Tracking update by themselves.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/auth/presentation/providers/session_provider.dart';
import 'package:food_delivery_app/features/orders/data/supabase_orders_repository.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * ordersProvider - the signed-in user's orders, newest first.
 **/
final ordersProvider = StreamProvider<List<Order>>((ref) {
  ref.watch(sessionUserIdProvider);
  return ref.watch(ordersRepositoryProvider).watchOrders();
});

/*
 * orderProvider - one order for Tracking.
 **/
final orderProvider = StreamProvider.autoDispose.family<Order, String>(
  (ref, id) => ref.watch(ordersRepositoryProvider).watchOrder(id),
);

final cancelOrderProvider =
    AsyncNotifierProvider.autoDispose<CancelOrderController, void>(
      CancelOrderController.new,
    );

/*
 * CancelOrderController - realtime refreshes the lists; invalidating
 * as well makes the change instant even if the socket is slow.
 **/
class CancelOrderController extends AsyncActionNotifier {
  Future<bool> cancel(String id) async {
    final ok = await run(
      () => ref.read(ordersRepositoryProvider).cancelOrder(id),
    );
    if (ok && ref.mounted) {
      ref.invalidate(ordersProvider);
      ref.invalidate(orderProvider(id));
    }
    return ok;
  }
}
