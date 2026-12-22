/*
 * cart_item_tile.dart - one cart line on the dark cart screen.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/quantity_stepper.dart';
import 'package:food_delivery_app/features/cart/domain/cart_item.dart';

/*
 * CartItemTile - photo, name, line total, size, stepper; in edit
 * mode a remove (x) button fades in at the top right.
 **/
class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.editing,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  static const double _photoWidth = 136;
  static const double _photoHeight = 117;

  final CartItem item;
  final bool editing;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final white = AppTextStyles.body.copyWith(color: AppColors.white);
    return SizedBox(
      height: _photoHeight,
      child: Row(
        children: [
          AppNetworkImage(
            url: item.food.imageUrl,
            width: _photoWidth,
            height: _photoHeight,
            borderRadius: BorderRadius.circular(AppSizes.radiusSheet),
            semanticLabel: item.food.name,
          ),
          const SizedBox(width: AppSizes.md + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.food.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: white.copyWith(fontSize: 18, height: 1.2),
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: editing ? 1 : 0,
                      duration: AppDurations.fast,
                      child: IgnorePointer(
                        ignoring: !editing,
                        child: IconButton(
                          tooltip: 'Remove ${item.food.name}',
                          onPressed: onRemove,
                          icon: const Icon(Icons.close, size: AppSizes.md),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.callEnd,
                            foregroundColor: AppColors.white,
                            fixedSize: const Size.square(27),
                            minimumSize: const Size.square(27),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  Formatters.money(item.lineTotalCents),
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.size?.label ?? '',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                    QuantityStepper(
                      value: item.quantity,
                      dark: false,
                      onChanged: onQuantityChanged,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
