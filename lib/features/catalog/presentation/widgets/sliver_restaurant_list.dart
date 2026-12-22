/*
 * sliver_restaurant_list.dart - restaurant cards as a sliver, with
 * loading, error and empty states (Home and Category screens).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';
import 'package:food_delivery_app/features/catalog/presentation/widgets/restaurant_card.dart';

/*
 * SliverRestaurantList - [filter] hides non-matching restaurants
 * (used by the Filter dialog) without refetching.
 **/
class SliverRestaurantList extends StatelessWidget {
  const SliverRestaurantList({
    super.key,
    required this.value,
    required this.onRetry,
    this.filter,
  });

  final AsyncValue<List<Restaurant>> value;
  final VoidCallback onRetry;
  final bool Function(Restaurant restaurant)? filter;

  @override
  Widget build(BuildContext context) {
    final loaded = value.value;
    if (loaded == null) {
      // Loading or failed: a fixed-height box keeps the spinner visible.
      return SliverToBoxAdapter(
        child: SizedBox(
          height: AppSizes.restaurantImageHeight * 2,
          child: AsyncValueView<List<Restaurant>>(
            value: value,
            onRetry: onRetry,
            data: (_) => const SizedBox.shrink(),
          ),
        ),
      );
    }
    final restaurants = filter == null ? loaded : loaded.where(filter!).toList();
    if (restaurants.isEmpty) {
      return const SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'No restaurants found',
          message: 'Try another category or loosen your filters.',
        ),
      );
    }
    return SliverList.separated(
      itemCount: restaurants.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSizes.md),
      itemBuilder: (_, index) => RestaurantCard(restaurant: restaurants[index]),
    );
  }
}
