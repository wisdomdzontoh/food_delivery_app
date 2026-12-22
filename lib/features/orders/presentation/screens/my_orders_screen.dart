/*
 * my_orders_screen.dart - Ongoing and History tabs.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/orders/presentation/providers/orders_providers.dart';
import 'package:food_delivery_app/features/orders/presentation/widgets/order_card.dart';
import 'package:food_delivery_app/features/orders/presentation/widgets/rate_order_sheet.dart';
import 'package:food_delivery_app/features/reviews/presentation/providers/reviews_controller.dart';

/*
 * MyOrdersScreen - DefaultTabController wires TabBar to TabBarView
 * without a hand-made controller.
 **/
class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(cancelOrderProvider, context);
    final orders = ref.watch(ordersProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenTopBar(title: 'My Orders'),
              const TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textHint,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: AppColors.divider,
                labelStyle: AppTextStyles.bodySmall,
                tabs: [Tab(text: 'Ongoing'), Tab(text: 'History')],
              ),
              Expanded(
                child: AsyncValueView<List<Order>>(
                  value: orders,
                  onRetry: () => ref.invalidate(ordersProvider),
                  data: (all) => TabBarView(
                    children: [
                      _OrderList(
                        orders: [
                          for (final o in all)
                            if (!o.status.isFinished) o,
                        ],
                        empty: const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No ongoing orders',
                          message: 'Orders you place will show up here.',
                        ),
                      ),
                      _OrderList(
                        orders: [
                          for (final o in all)
                            if (o.status.isFinished) o,
                        ],
                        empty: const EmptyState(
                          icon: Icons.history,
                          title: 'No past orders yet',
                          message: 'Your delivered orders will appear here.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/*
 * _OrderList - pull-to-refresh list of OrderCards.
 **/
class _OrderList extends ConsumerWidget {
  const _OrderList({required this.orders, required this.empty});

  final List<Order> orders;
  final Widget empty;

  /*
   * _confirmCancel - destructive action: ask first.
   **/
  Future<void> _confirmCancel(
    BuildContext context,
    WidgetRef ref,
    Order order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel order?'),
        content: Text('Order ${order.reference} will be canceled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep order'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Cancel order',
              style: AppTextStyles.link.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await ref.read(cancelOrderProvider.notifier).cancel(order.id);
    if (ok && context.mounted) AppSnackBar.show(context, 'Order canceled');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);
    final canceling = ref.watch(cancelOrderProvider).isLoading;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.refresh(ordersProvider.future),
      child: orders.isEmpty
          ? ListView(children: [const SizedBox(height: AppSizes.xxl), empty])
          : ListView.separated(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSizes.xl),
              itemBuilder: (_, i) {
                final order = orders[i];
                if (!order.status.isFinished) {
                  return OrderCard(
                    order: order,
                    primaryLabel: 'Track Order',
                    onPrimary: () => navigator.pushNamed(
                      AppRoutes.tracking,
                      arguments: order.id,
                    ),
                    secondaryLabel: 'Cancel',
                    secondaryBusy: canceling,
                    onSecondary: () => _confirmCancel(context, ref, order),
                  );
                }
                return OrderCard(
                  order: order,
                  primaryLabel: 'Re-Order',
                  onPrimary: () => navigator.pushNamed(
                    AppRoutes.restaurant,
                    arguments: order.restaurantId,
                  ),
                  secondaryLabel: 'Rate',
                  onSecondary: () async {
                    final rating = await RateOrderSheet.show(context, order);
                    if (rating == null || !context.mounted) return;
                    // Saved to the server; shows in User Reviews.
                    try {
                      await ref
                          .read(reviewsProvider.notifier)
                          .addForOrder(order, rating.stars, rating.comment);
                      if (!context.mounted) return;
                      AppSnackBar.show(
                        context,
                        'Thanks for rating ${rating.stars} stars!',
                      );
                    } catch (error) {
                      if (!context.mounted) return;
                      AppSnackBar.show(context, AppException.messageFor(error));
                    }
                  },
                );
              },
            ),
    );
  }
}
