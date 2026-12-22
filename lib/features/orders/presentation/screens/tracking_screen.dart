/*
 * tracking_screen.dart - live map with a draggable order sheet:
 * restaurant, ETA, delivery steps and the courier.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_shadows.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/orders/presentation/providers/orders_providers.dart';
import 'package:food_delivery_app/features/orders/presentation/widgets/courier_card.dart';
import 'package:food_delivery_app/features/orders/presentation/widgets/tracking_map.dart';
import 'package:food_delivery_app/features/orders/presentation/widgets/tracking_timeline.dart';

/*
 * TrackingScreen - the map fills the screen; the sheet can be dragged
 * between a peek and most of the screen.
 **/
class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider(orderId));
    return Scaffold(
      body: AsyncValueView<Order>(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        data: (data) => Stack(
          children: [
            Positioned.fill(child: TrackingMap(route: data.route)),
            SafeArea(
              child: ScreenTopBar(
                title: 'Track Order',
                leading: CircleIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  background: AppColors.white,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.48,
              minChildSize: 0.22,
              maxChildSize: 0.9,
              builder: (_, scroll) => _OrderSheet(
                order: data,
                controller: scroll,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _OrderSheet - the sheet's list must use [controller] so dragging
 * the content also resizes the sheet.
 **/
class _OrderSheet extends StatelessWidget {
  const _OrderSheet({required this.order, required this.controller});

  final Order order;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusSheet),
        ),
        boxShadow: AppShadows.card,
      ),
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenPadding,
          AppSizes.sm,
          AppSizes.screenPadding,
          AppSizes.xl,
        ),
        children: [
          Center(
            child: Container(
              width: AppSizes.xxl - AppSizes.sm,
              height: AppSizes.xs + 1,
              margin: const EdgeInsets.only(bottom: AppSizes.lg),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSizes.radiusPill),
              ),
            ),
          ),
          _RestaurantSummary(order: order),
          const SizedBox(height: AppSizes.xl),
          Center(
            child: Text(
              Formatters.minutes(order.etaMinutes),
              style: AppTextStyles.displayTitle.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Center(
            child: Text(
              'ESTIMATED DELIVERY TIME',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xl),
          if (order.status == OrderStatus.canceled)
            Text(
              'This order was canceled.',
              style: AppTextStyles.body.copyWith(color: AppColors.error),
            )
          else
            TrackingTimeline(current: order.step),
          if (order.courier != null) ...[
            const Divider(height: AppSizes.xl, color: AppColors.divider),
            CourierCard(orderId: order.id, courier: order.courier!),
          ],
        ],
      ),
    );
  }
}

/*
 * _RestaurantSummary - photo, restaurant, time ordered, item lines.
 **/
class _RestaurantSummary extends StatelessWidget {
  const _RestaurantSummary({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final muted = AppTextStyles.bodySmall.copyWith(color: AppColors.textHint);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppNetworkImage(
          url: order.imageUrl,
          width: AppSizes.thumbnail,
          height: AppSizes.thumbnail,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        const SizedBox(width: AppSizes.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.restaurantName, style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSizes.xs),
              Text(
                'Ordered at ${Formatters.shortDateTime(order.placedAt)}',
                style: muted,
              ),
              const SizedBox(height: AppSizes.sm),
              for (final line in order.lines)
                Text(
                  '${line.quantity}x ${line.name}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textBody,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
