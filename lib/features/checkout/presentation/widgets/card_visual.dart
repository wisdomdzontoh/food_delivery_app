/*
 * card_visual.dart - a saved card drawn like a physical card.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/checkout/presentation/widgets/brand_logo.dart';

/*
 * CardVisual - credit-card aspect ratio (85.6 x 54 mm).
 **/
class CardVisual extends StatelessWidget {
  const CardVisual({super.key, required this.card});

  static const double _aspectRatio = 85.6 / 54;

  final SavedCard card;

  @override
  Widget build(BuildContext context) {
    final muted = AppTextStyles.label.copyWith(color: AppColors.textOnDark);
    final value = AppTextStyles.cardTitle.copyWith(color: AppColors.white);
    return Semantics(
      label: '${card.brand.label} ending in ${card.last4}, '
          'expires ${card.expiry}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: _aspectRatio,
        child: Container(
          padding: const EdgeInsets.all(AppSizes.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radiusSheet),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.darkNavy, AppColors.dark],
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.sim_card_outlined, color: AppColors.accentGold),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.sm,
                      vertical: AppSizes.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: BrandLogo(method: card.brand, height: AppSizes.lg),
                  ),
                ],
              ),
              const Spacer(),
              FittedBox(
                child: Text(
                  '****  ****  ****  ${card.last4}',
                  style: AppTextStyles.price.copyWith(
                    color: AppColors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CARD HOLDER', style: muted),
                        Text(
                          card.holderName,
                          overflow: TextOverflow.ellipsis,
                          style: value,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('EXPIRES', style: muted),
                      Text(card.expiry, style: value),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
