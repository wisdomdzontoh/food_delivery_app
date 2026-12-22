/*
 * order_card.dart - one order on My Orders, with its two actions.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * OrderCard - the parent supplies the callbacks, so the card stays
 * a pure view (easy to reuse and test).
 **/
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    this.secondaryBusy = false,
  });

  static const double _thumb = 60;
  static const double _buttonHeight = 38;

  final Order order;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback? onSecondary;
  final bool secondaryBusy;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (order.status) {
      OrderStatus.completed => AppColors.success,
      OrderStatus.canceled => AppColors.error,
      OrderStatus.ongoing => AppColors.primary,
    };
    final muted = AppTextStyles.label.copyWith(
      fontSize: 12,
      color: AppColors.textHint,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(order.category, style: AppTextStyles.bodySmall),
            if (order.status.isFinished) ...[
              const SizedBox(width: AppSizes.lg),
              Text(
                order.status.label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        const Divider(height: AppSizes.xl, color: AppColors.divider),
        Row(
          children: [
            AppNetworkImage(
              url: order.imageUrl,
              width: _thumb,
              height: _thumb,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            const SizedBox(width: AppSizes.md - 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.restaurantName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textHeading,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        order.reference,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textHint,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSizes.sm,
                    children: [
                      Text(
                        Formatters.money(order.totalCents),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textHeading,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text('|', style: muted),
                      Text(Formatters.shortDateTime(order.placedAt), style: muted),
                      const Text('\u2022', style: TextStyle(color: AppColors.textHint)),
                      Text(Formatters.itemCount(order.itemCount), style: muted),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.lg),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: _buttonHeight,
                child: ElevatedButton(
                  onPressed: onPrimary,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(_buttonHeight),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    textStyle: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(primaryLabel),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.md + 4),
            Expanded(
              child: SizedBox(
                height: _buttonHeight,
                child: OutlinedButton(
                  onPressed: secondaryBusy ? null : onSecondary,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    textStyle: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: secondaryBusy
                      ? const SizedBox.square(
                          dimension: AppSizes.md,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : Text(secondaryLabel),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
