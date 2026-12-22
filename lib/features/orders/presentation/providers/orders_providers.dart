/*
 * orders_providers.dart - order list, single order, and cancel action.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/orders/data/demo_orders_repository.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * ordersProvider - all orders; invalidated after placing/canceling.
 **/
final ordersProvider = FutureProvider<List<Order>>(
  (ref) => ref.watch(ordersRepositoryProvider).fetchOrders(),
);

/*
 * orderProvider - one order for Tracking.
 **/
final orderProvider = FutureProvider.autoDispose.family<Order, String>(
  (ref, id) => ref.watch(ordersRepositoryProvider).fetchOrder(id),
);

final cancelOrderProvider =
    AsyncNotifierProvider.autoDispose<CancelOrderController, void>(
      CancelOrderController.new,
    );

/*
 * CancelOrderController - refreshes the lists after success.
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
