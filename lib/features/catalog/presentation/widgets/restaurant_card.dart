/*
 * restaurant_card.dart - large restaurant tile (Home, Category).
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/meta_info_row.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * RestaurantCard - cover photo, name, cuisines, meta row. Tapping
 * opens the restaurant. Hero animates the cover into the next page.
 **/
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({super.key, required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.restaurant, arguments: restaurant.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'restaurant-${restaurant.id}',
              child: AppNetworkImage(
                url: restaurant.coverUrl,
                height: AppSizes.restaurantImageHeight,
                width: double.infinity,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                semanticLabel: restaurant.name,
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              restaurant.name,
              style: AppTextStyles.sectionTitle.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              restaurant.tagLine,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            MetaInfoRow(
              rating: restaurant.rating,
              deliveryFeeCents: restaurant.deliveryFeeCents,
              deliveryMinutes: restaurant.deliveryMinutes,
            ),
          ],
        ),
      ),
    );
  }
}
