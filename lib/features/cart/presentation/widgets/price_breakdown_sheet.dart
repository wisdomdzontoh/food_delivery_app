/*
 * price_breakdown_sheet.dart - "Breakdown >" bottom sheet listing
 * subtotal, delivery and total.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/features/cart/domain/cart_item.dart';

/*
 * PriceBreakdownSheet - read-only summary.
 **/
abstract final class PriceBreakdownSheet {
  static Future<void> show(BuildContext context, CartTotals totals) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            0,
            AppSizes.screenPadding,
            AppSizes.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Price breakdown', style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSizes.lg),
              _Row('Subtotal', totals.subtotalCents),
              _Row('Delivery fee', totals.deliveryCents, freeWhenZero: true),
              const Divider(height: AppSizes.xl, color: AppColors.divider),
              _Row('Total', totals.totalCents, bold: true),
            ],
          ),
        ),
      ),
    );
  }
}

/*
 * _Row - label left, amount right.
 **/
class _Row extends StatelessWidget {
  const _Row(
    this.label,
    this.cents, {
    this.bold = false,
    this.freeWhenZero = false,
  });

  final String label;
  final int cents;
  final bool bold;
  final bool freeWhenZero;

  @override
  Widget build(BuildContext context) {
    final style = bold ? AppTextStyles.price : AppTextStyles.body;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            freeWhenZero && cents == 0 ? 'Free' : Formatters.money(cents),
            style: style,
          ),
        ],
      ),
    );
  }
}
