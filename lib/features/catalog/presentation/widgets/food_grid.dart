/*
 * food_grid.dart - 2-column sliver grid of FoodCards.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/food_card.dart';

/*
 * SliverFoodGrid - a sliver so it scrolls together with the headers
 * around it inside one CustomScrollView (lazy: only visible cards build).
 **/
class SliverFoodGrid extends StatelessWidget {
  const SliverFoodGrid({super.key, required this.foods});

  final List<FoodItem> foods;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
      sliver: SliverGrid.builder(
        itemCount: foods.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSizes.lg,
          crossAxisSpacing: AppSizes.lg - AppSizes.xs,
          childAspectRatio: FoodCard.aspectRatio,
        ),
        itemBuilder: (_, index) => FoodCard(food: foods[index]),
      ),
    );
  }
}
