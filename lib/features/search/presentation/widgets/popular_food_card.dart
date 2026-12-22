/*
 * popular_food_card.dart - "Popular Fast Food" card for a horizontal
 * carousel: the photo pops out above a white card.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_shadows.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';

/*
 * PopularFoodCard - fixed width for the carousel.
 **/
class PopularFoodCard extends StatelessWidget {
  const PopularFoodCard({super.key, required this.food});

  static const double width = AppSizes.foodCardWidth;
  static const double height = 160;
  static const double _photoOverlap = AppSizes.lg;

  final FoodItem food;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            top: _photoOverlap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusSheet),
                boxShadow: AppShadows.card,
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: AppColors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSizes.radiusSheet),
                onTap: () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.foodDetails, arguments: food.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md - 2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppNetworkImage(
                          url: food.imageUrl,
                          width: double.infinity,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusLg,
                          ),
                          semanticLabel: food.name,
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        food.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        food.restaurantName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.textBody,
                        ),
                      ),
                      const SizedBox(height: AppSizes.md - 2),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
