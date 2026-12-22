/*
 * favourites_screen.dart - dishes the user hearted.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/cart/presentation/widgets/cart_button.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:food_delivery_app/features/catalog/presentation/providers/favourites_provider.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/food_grid.dart';

/*
 * FavouritesScreen - filters the full menu by the favourite ids, so
 * un-hearting on Food Details updates this list on return.
 **/
class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  static const FoodQuery _all = (categoryId: null, restaurantId: null);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(favouritesProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'Favourites', actions: [CartButton()]),
            Expanded(
              child: AsyncValueView<List<FoodItem>>(
                value: ref.watch(foodsProvider(_all)),
                onRetry: () => ref.invalidate(foodsProvider(_all)),
                data: (foods) {
                  final favourites = [
                    for (final f in foods)
                      if (ids.contains(f.id)) f,
                  ];
                  if (favourites.isEmpty) {
                    return const EmptyState(
                      icon: Icons.favorite_border,
                      title: 'No favourites yet',
                      message: 'Tap the heart on a dish to save it here.',
                    );
                  }
                  return CustomScrollView(
                    slivers: [
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSizes.md),
                      ),
                      SliverFoodGrid(foods: favourites),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSizes.xl),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
