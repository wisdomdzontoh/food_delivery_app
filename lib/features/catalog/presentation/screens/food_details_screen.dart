/*
 * food_details_screen.dart - one dish: photo, info, size, ingredients
 * and the add-to-cart panel.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_back_button.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/meta_info_row.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/quantity_stepper.dart';
import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/favourites_provider.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/ingredient_grid.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/size_selector.dart';

/*
 * FoodDetailsScreen - loads the dish by id (works from deep links
 * and notifications too, not only from a card that had the data).
 **/
class FoodDetailsScreen extends ConsumerWidget {
  const FoodDetailsScreen({super.key, required this.foodId});

  final String foodId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final food = ref.watch(foodProvider(foodId));
    return Scaffold(
      body: food.hasValue
          ? _FoodDetailsBody(food: food.requireValue)
          : SafeArea(
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(AppSizes.md),
                      child: AppBackButton(),
                    ),
                  ),
                  Expanded(
                    child: AsyncValueView<FoodItem>(
                      value: food,
                      onRetry: () => ref.invalidate(foodProvider(foodId)),
                      data: (_) => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/*
 * _FoodDetailsBody - Stateful for the size and quantity choice.
 **/
class _FoodDetailsBody extends ConsumerStatefulWidget {
  const _FoodDetailsBody({required this.food});

  final FoodItem food;

  @override
  ConsumerState<_FoodDetailsBody> createState() => _FoodDetailsBodyState();
}

class _FoodDetailsBodyState extends ConsumerState<_FoodDetailsBody> {
  late FoodSize? _size = widget.food.sizes.isEmpty
      ? null
      : widget.food.sizes[widget.food.sizes.length > 1 ? 1 : 0];
  int _quantity = 1;

  /*
   * _addToCart - adds, confirms, and offers a shortcut to the cart.
   **/
  void _addToCart() {
    final food = widget.food;
    ref.read(cartProvider.notifier).add(food, size: _size, quantity: _quantity);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$_quantity x ${food.name} added to cart'),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: AppColors.primaryLight,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final isFavourite = ref.watch(favouritesProvider).contains(food.id);
    final total = food.priceFor(_size) * _quantity;
    final topInset = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Hero(
                      tag: 'food-${food.id}',
                      child: AppNetworkImage(
                        url: food.imageUrl,
                        height: AppSizes.detailHeaderHeight + topInset,
                        width: double.infinity,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(AppSizes.xl),
                        ),
                        semanticLabel: food.name,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    sliver: SliverList.list(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: _RestaurantChip(food: food),
                        ),
                        const SizedBox(height: AppSizes.md),
                        Text(
                          food.name,
                          style: AppTextStyles.sectionTitle.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          food.description,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textHint,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: AppSizes.lg),
                        MetaInfoRow(
                          rating: food.rating,
                          deliveryFeeCents: food.deliveryFeeCents,
                          deliveryMinutes: food.deliveryMinutes,
                        ),
                        if (food.sizes.isNotEmpty) ...[
                          const SizedBox(height: AppSizes.lg),
                          SizeSelector(
                            sizes: food.sizes,
                            selected: _size,
                            onSelected: (s) => setState(() => _size = s),
                          ),
                        ],
                        if (food.ingredients.isNotEmpty) ...[
                          const SizedBox(height: AppSizes.lg),
                          Text(
                            'INGREDIENTS',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textHeading,
                            ),
                          ),
                          const SizedBox(height: AppSizes.md),
                          IngredientGrid(ingredients: food.ingredients),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: topInset + AppSizes.sm,
                left: AppSizes.screenPadding - AppSizes.xs,
                right: AppSizes.screenPadding - AppSizes.xs,
                child: Row(
                  children: [
                    const _FloatingBack(),
                    const Spacer(),
                    CircleIconButton(
                      icon: isFavourite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      tooltip: isFavourite
                          ? 'Remove from favourites'
                          : 'Add to favourites',
                      background: AppColors.white,
                      foreground: isFavourite
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      onPressed: () =>
                          ref.read(favouritesProvider.notifier).toggle(food.id),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _AddToCartPanel(
          totalCents: total,
          quantity: _quantity,
          onQuantityChanged: (q) => setState(() => _quantity = q),
          onAdd: _addToCart,
        ),
      ],
    );
  }
}

/*
 * _FloatingBack - white circle back button over the photo.
 **/
class _FloatingBack extends StatelessWidget {
  const _FloatingBack();

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: Icons.arrow_back_ios_new_rounded,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      background: AppColors.white,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}

/*
 * _RestaurantChip - outlined pill linking to the restaurant.
 **/
class _RestaurantChip extends StatelessWidget {
  const _RestaurantChip({required this.food});

  final FoodItem food;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.restaurant, arguments: food.restaurantId),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
      ),
      icon: const Icon(
        Icons.storefront_outlined,
        color: AppColors.primary,
        size: AppSizes.md + AppSizes.xs,
      ),
      label: Text(food.restaurantName, style: AppTextStyles.bodySmall.copyWith(
        color: AppColors.textPrimary,
      )),
    );
  }
}

/*
 * _AddToCartPanel - grey rounded panel pinned to the bottom.
 **/
class _AddToCartPanel extends StatelessWidget {
  const _AddToCartPanel({
    required this.totalCents,
    required this.quantity,
    required this.onQuantityChanged,
    required this.onAdd,
  });

  final int totalCents;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.bottomPanelRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            AppSizes.lg - AppSizes.xs,
            AppSizes.screenPadding,
            AppSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        Formatters.money(totalCents),
                        style: AppTextStyles.priceLarge,
                      ),
                    ),
                  ),
                  QuantityStepper(
                    value: quantity,
                    onChanged: onQuantityChanged,
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),
              PrimaryButton(label: 'Add to cart', onPressed: onAdd),
            ],
          ),
        ),
      ),
    );
  }
}
