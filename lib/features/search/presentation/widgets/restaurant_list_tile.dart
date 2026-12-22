/*
 * restaurant_list_tile.dart - compact restaurant row (thumbnail, name,
 * rating) used by "Suggested Restaurants" and search results.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * RestaurantListTile - InkWell row; the parent adds dividers.
 **/
class RestaurantListTile extends StatelessWidget {
  const RestaurantListTile({super.key, required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.restaurant, arguments: restaurant.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.md - 2),
        child: Row(
          children: [
            AppNetworkImage(
              url: restaurant.coverUrl,
              width: AppSizes.thumbnail - 3,
              height: AppSizes.xxl + AppSizes.xs,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            const SizedBox(width: AppSizes.md - 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.iconStar,
                        height: AppSizes.md,
                      ),
                      const SizedBox(width: AppSizes.xs),
                      Text(
                        restaurant.rating.toStringAsFixed(1),
                        style: AppTextStyles.meta,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
