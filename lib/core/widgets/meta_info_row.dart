/*
 * meta_info_row.dart - the "star 4.7   truck Free   clock 20 min" row
 * shown on restaurant cards, restaurant pages and food details.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';

/*
 * MetaInfoRow - takes raw values and formats them itself, so every
 * screen shows them the same way. Wrap lets it break on tiny screens
 * or large accessibility font sizes instead of overflowing.
 **/
class MetaInfoRow extends StatelessWidget {
  const MetaInfoRow({
    super.key,
    required this.rating,
    required this.deliveryFeeCents,
    required this.deliveryMinutes,
  });

  final double rating;
  final int deliveryFeeCents;
  final int deliveryMinutes;

  /*
   * build - the rating is bold like Figma; a zero fee reads "Free".
   **/
  @override
  Widget build(BuildContext context) {
    final fee = deliveryFeeCents == 0
        ? 'Free'
        : Formatters.money(deliveryFeeCents);
    return Wrap(
      spacing: AppSizes.xl,
      runSpacing: AppSizes.sm,
      children: [
        _MetaItem(
          asset: AppAssets.iconStar,
          text: rating.toStringAsFixed(1),
          style: AppTextStyles.price,
          semantics: 'Rated ${rating.toStringAsFixed(1)}',
        ),
        _MetaItem(
          asset: AppAssets.iconDelivery,
          text: fee,
          semantics: 'Delivery $fee',
        ),
        _MetaItem(
          asset: AppAssets.iconClock,
          text: Formatters.minutes(deliveryMinutes),
          semantics: 'Delivers in ${Formatters.minutes(deliveryMinutes)}',
        ),
      ],
    );
  }
}

/*
 * _MetaItem - one icon + value pair read as a single phrase.
 **/
class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.asset,
    required this.text,
    required this.semantics,
    this.style = AppTextStyles.meta,
  });

  final String asset;
  final String text;
  final String semantics;
  final TextStyle style;

  /*
   * build - icon box fixed to 20 px high so the texts line up.
   **/
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(asset, height: AppSizes.lg - AppSizes.xs),
          const SizedBox(width: AppSizes.sm),
          Text(text, style: style),
        ],
      ),
    );
  }
}
