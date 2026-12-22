/*
 * demo_catalog_repository.dart - CatalogRepository backed by local
 * sample data, with a short delay so loading states are visible.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/features/catalog/data/demo_catalog_data.dart';
import 'package:food_delivery_app/features/catalog/domain/catalog_repository.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * catalogRepositoryProvider - swap DemoCatalogRepository for the API
 * implementation here; no screen changes needed.
 **/
final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => DemoCatalogRepository(),
);

/*
 * DemoCatalogRepository - filters the in-memory lists.
 **/
class DemoCatalogRepository implements CatalogRepository {
  DemoCatalogRepository({this.delay = AppDurations.demoReadDelay});

  final Duration delay;

  /*
   * _isAll - null and "all" both mean no category filter.
   **/
  bool _isAll(String? categoryId) =>
      categoryId == null || categoryId == FoodCategory.allId;

  @override
  Future<List<FoodCategory>> categories() async {
    await Future<void>.delayed(delay);
    return DemoCatalogData.categories;
  }

  @override
  Future<List<Restaurant>> restaurants({String? categoryId}) async {
    await Future<void>.delayed(delay);
    return [
      for (final r in DemoCatalogData.restaurants)
        if (_isAll(categoryId) || r.categoryIds.contains(categoryId)) r,
    ];
  }

  @override
  Future<Restaurant> restaurant(String id) async {
    await Future<void>.delayed(delay);
    for (final r in DemoCatalogData.restaurants) {
      if (r.id == id) return r;
    }
    throw const AppException('This restaurant is no longer available.');
  }

  @override
  Future<List<FoodItem>> foods({
    String? categoryId,
    String? restaurantId,
  }) async {
    await Future<void>.delayed(delay);
    return [
      for (final f in DemoCatalogData.foods)
        if ((_isAll(categoryId) || f.categoryId == categoryId) &&
            (restaurantId == null || f.restaurantId == restaurantId))
          f,
    ];
  }

  @override
  Future<FoodItem> food(String id) async {
    await Future<void>.delayed(delay);
    for (final f in DemoCatalogData.foods) {
      if (f.id == id) return f;
    }
    throw const AppException('This dish is no longer available.');
  }

  @override
  Future<List<FoodItem>> popularFoods() async {
    await Future<void>.delayed(delay);
    final sorted = [...DemoCatalogData.foods]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(6).toList();
  }

  /*
   * search - case-insensitive match on names, tags and categories.
   **/
  @override
  Future<SearchResults> search(String query) async {
    await Future<void>.delayed(delay);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const SearchResults(restaurants: [], foods: []);
    return SearchResults(
      restaurants: [
        for (final r in DemoCatalogData.restaurants)
          if (r.name.toLowerCase().contains(q) ||
              r.tags.any((t) => t.toLowerCase().contains(q)))
            r,
      ],
      foods: [
        for (final f in DemoCatalogData.foods)
          if (f.name.toLowerCase().contains(q) ||
              f.categoryId.replaceAll('-', ' ').contains(q))
            f,
      ],
    );
  }
}
