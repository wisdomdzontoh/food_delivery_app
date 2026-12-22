/*
 * payment_method_tile.dart - one square in the method picker row.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/checkout/presentation/widgets/brand_logo.dart';

/*
 * PaymentMethodTile - grey tile; selected gets an orange border and
 * a check badge in the corner (Figma).
 **/
class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethodType method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.radiusMd);
    return Semantics(
      button: true,
      selected: selected,
      label: method.label,
      excludeSemantics: true,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              InkWell(
                borderRadius: radius,
                onTap: onTap,
                child: AnimatedContainer(
                  duration: AppDurations.fast,
                  width: BrandTileSize.width,
                  height: BrandTileSize.height,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.white : AppColors.inputFill,
                    borderRadius: radius,
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.transparent,
                      width: 2,
                    ),
                  ),
                  child: BrandLogo(method: method),
                ),
              ),
              if (selected)
                const Positioned(
                  top: -AppSizes.sm + 1,
                  right: -AppSizes.sm + 1,
                  child: CircleAvatar(
                    radius: BrandTileSize.check / 2,
                    backgroundColor: AppColors.primary,
                    child: Icon(
                      Icons.check,
                      size: AppSizes.md - 2,
                      color: AppColors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            method.label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }
}
