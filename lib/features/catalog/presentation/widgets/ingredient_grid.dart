/*
 * ingredient_grid.dart - the "INGREDIENTS" bubbles on Food Details.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';

/*
 * IngredientGrid - Wrap flows bubbles onto as many rows as needed.
 **/
class IngredientGrid extends StatelessWidget {
  const IngredientGrid({super.key, required this.ingredients});

  final List<Ingredient> ingredients;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.md + 3,
      runSpacing: AppSizes.md,
      children: [
        for (final ingredient in ingredients) _Bubble(ingredient: ingredient),
      ],
    );
  }
}

/*
 * _Bubble - emoji in a pale orange circle, name (and allergy note).
 **/
class _Bubble extends StatelessWidget {
  const _Bubble({required this.ingredient});

  final Ingredient ingredient;

  @override
  Widget build(BuildContext context) {
    final name = ingredient.isAllergen
        ? '${ingredient.name}\n(Allergy)'
        : ingredient.name;
    return Semantics(
      label: ingredient.isAllergen
          ? '${ingredient.name}, allergen'
          : ingredient.name,
      excludeSemantics: true,
      child: SizedBox(
        width: AppSizes.ingredientIcon,
        child: Column(
          children: [
            Container(
              width: AppSizes.ingredientIcon,
              height: AppSizes.ingredientIcon,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primaryPale,
                shape: BoxShape.circle,
              ),
              child: Text(
                ingredient.emoji,
                style: const TextStyle(fontSize: AppSizes.lg - 2),
              ),
            ),
            const SizedBox(height: AppSizes.xs + 2),
            Text(
              name,
              textAlign: TextAlign.center,
              style: AppTextStyles.label.copyWith(
                fontSize: 12,
                color: ingredient.isAllergen
                    ? AppColors.error
                    : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
