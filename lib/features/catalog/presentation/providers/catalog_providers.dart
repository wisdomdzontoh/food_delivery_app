/*
 * catalog_providers.dart - read-only catalog data for the screens.
 * FutureProvider caches the result and exposes AsyncValue (loading /
 * error / data); `.family` creates one cached entry per argument.
 * autoDispose frees per-item entries once no screen shows them.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/catalog/data/supabase_catalog_repository.dart';
import 'package:food_delivery_app/features/catalog/domain/catalog_repository.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * FoodQuery - a Dart record: records compare by value, so two equal
 * queries share one cached family entry.
 **/
typedef FoodQuery = ({String? categoryId, String? restaurantId});

final categoriesProvider = FutureProvider<List<FoodCategory>>(
  (ref) => ref.watch(catalogRepositoryProvider).categories(),
);

final restaurantsProvider = FutureProvider.family<List<Restaurant>, String?>(
  (ref, categoryId) => ref
      .watch(catalogRepositoryProvider)
      .restaurants(categoryId: categoryId),
);

final restaurantProvider = FutureProvider.autoDispose
    .family<Restaurant, String>(
      (ref, id) => ref.watch(catalogRepositoryProvider).restaurant(id),
    );

final foodsProvider = FutureProvider.autoDispose
    .family<List<FoodItem>, FoodQuery>(
      (ref, query) => ref
          .watch(catalogRepositoryProvider)
          .foods(
            categoryId: query.categoryId,
            restaurantId: query.restaurantId,
          ),
    );

final foodProvider = FutureProvider.autoDispose.family<FoodItem, String>(
  (ref, id) => ref.watch(catalogRepositoryProvider).food(id),
);

final popularFoodsProvider = FutureProvider<List<FoodItem>>(
  (ref) => ref.watch(catalogRepositoryProvider).popularFoods(),
);

final searchResultsProvider = FutureProvider.autoDispose
    .family<SearchResults, String>(
      (ref, query) => ref.watch(catalogRepositoryProvider).search(query),
    );
