/*
 * food_card.dart - compact dish card for 2-column grids (Category,
 * Restaurant, Search) with a quick "+" add-to-cart button.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_shadows.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';

/*
 * FoodCard - sized by its grid cell. The photo sits inside the card's
 * top so the layout never depends on fixed Figma offsets.
 **/
class FoodCard extends ConsumerWidget {
  const FoodCard({super.key, required this.food});

  // Grid cell width / height that fits photo + three text lines.
  static const double aspectRatio = 0.72;

  final FoodItem food;

  /*
   * _quickAdd - adds the smallest size; details screen offers more.
   **/
  void _quickAdd(BuildContext context, WidgetRef ref) {
    ref
        .read(cartProvider.notifier)
        .add(food, size: food.sizes.isEmpty ? null : food.sizes.first);
    AppSnackBar.show(context, '${food.name} added to cart');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radius = BorderRadius.circular(AppSizes.radiusSheet);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.foodDetails, arguments: food.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.sm + AppSizes.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Hero(
                    tag: 'food-${food.id}',
                    child: AppNetworkImage(
                      url: food.imageUrl,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      semanticLabel: food.name,
                    ),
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Formatters.money(food.priceCents),
                        style: AppTextStyles.price,
                      ),
                    ),
                    AddButton(onPressed: () => _quickAdd(context, ref)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
 * AddButton - the round orange "+" (30 px, 48 px tap target).
 **/
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Add to cart',
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: AppSizes.md + AppSizes.xs),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        fixedSize: const Size.square(AppSizes.addButton),
        minimumSize: const Size.square(AppSizes.addButton),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
