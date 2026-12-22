/*
 * supabase_catalog_repository.dart - menu read from Postgres.
 * Row -> model mapping lives in CatalogMapper (one place to change if
 * a column is renamed).
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/features/catalog/domain/catalog_repository.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * catalogRepositoryProvider - the app-wide CatalogRepository.
 **/
final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => SupabaseCatalogRepository(ref.watch(supabaseClientProvider)),
);

/*
 * SupabaseCatalogRepository - read-only (RLS: menu is public).
 **/
class SupabaseCatalogRepository implements CatalogRepository {
  const SupabaseCatalogRepository(this._client);

  final SupabaseClient _client;

  // Embeds the restaurant so cards show its name and delivery fee.
  static const String _foodColumns =
      '*, restaurants(name, delivery_fee_cents)';

  static bool _isAll(String? id) => id == null || id == FoodCategory.allId;

  @override
  Future<List<FoodCategory>> categories() => supabaseGuard(() async {
    final rows = await _client.from('category_summaries').select().order('sort');
    return rows.map(CatalogMapper.category).toList();
  });

  @override
  Future<List<Restaurant>> restaurants({String? categoryId}) =>
      supabaseGuard(() async {
        var query = _client.from('restaurants').select();
        if (!_isAll(categoryId)) {
          query = query.contains('category_ids', [categoryId!]);
        }
        final rows = await query.order('rating', ascending: false);
        return rows.map(CatalogMapper.restaurant).toList();
      });

  @override
  Future<Restaurant> restaurant(String id) => supabaseGuard(() async {
    final row = await _client
        .from('restaurants')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (row == null) {
      throw const AppException('This restaurant is no longer available.');
    }
    return CatalogMapper.restaurant(row);
  });

  @override
  Future<List<FoodItem>> foods({String? categoryId, String? restaurantId}) =>
      supabaseGuard(() async {
        var query = _client
            .from('foods')
            .select(_foodColumns)
            .eq('is_available', true);
        if (!_isAll(categoryId)) query = query.eq('category_id', categoryId!);
        if (restaurantId != null) {
          query = query.eq('restaurant_id', restaurantId);
        }
        final rows = await query.order('rating', ascending: false);
        return rows.map(CatalogMapper.food).toList();
      });

  @override
  Future<FoodItem> food(String id) => supabaseGuard(() async {
    final row = await _client
        .from('foods')
        .select(_foodColumns)
        .eq('id', id)
        .maybeSingle();
    if (row == null) {
      throw const AppException('This dish is no longer available.');
    }
    return CatalogMapper.food(row);
  });

  @override
  Future<List<FoodItem>> popularFoods() => supabaseGuard(() async {
    final rows = await _client
        .from('foods')
        .select(_foodColumns)
        .eq('is_available', true)
        .order('rating', ascending: false)
        .limit(6);
    return rows.map(CatalogMapper.food).toList();
  });

  /*
   * search - two SQL functions (see migration); both run in parallel.
   **/
  @override
  Future<SearchResults> search(String query) => supabaseGuard(() async {
    final q = query.trim();
    if (q.isEmpty) return const SearchResults(restaurants: [], foods: []);
    final (restaurantRows, foodRows) = await (
      // .select() after rpc gives typed rows (and lets us embed).
      _client.rpc('search_restaurants', params: {'q': q}).select(),
      _client.rpc('search_foods', params: {'q': q}).select(_foodColumns),
    ).wait;
    return SearchResults(
      restaurants: restaurantRows.map(CatalogMapper.restaurant).toList(),
      foods: foodRows.map(CatalogMapper.food).toList(),
    );
  });
}

/*
 * CatalogMapper - JSON rows -> domain models.
 **/
abstract final class CatalogMapper {
  static List<String> _strings(Object? value) =>
      [for (final v in (value as List? ?? const [])) v as String];

  static FoodCategory category(Map<String, dynamic> row) => FoodCategory(
    id: row['id'] as String,
    name: row['name'] as String,
    imageUrl: row['image_url'] as String,
    startingPriceCents: row['starting_price_cents'] as int,
  );

  static Restaurant restaurant(Map<String, dynamic> row) => Restaurant(
    id: row['id'] as String,
    name: row['name'] as String,
    tags: _strings(row['tags']),
    description: row['description'] as String,
    imageUrls: _strings(row['image_urls']),
    rating: (row['rating'] as num).toDouble(),
    deliveryFeeCents: row['delivery_fee_cents'] as int,
    deliveryMinutes: row['delivery_minutes'] as int,
    categoryIds: _strings(row['category_ids']),
    priceTier: row['price_tier'] as int,
    // Unknown values (added server-side later) are skipped, not fatal.
    offers: {
      for (final name in _strings(row['offers']))
        for (final o in ServiceOffer.values)
          if (o.name == name) o,
    },
  );

  static FoodItem food(Map<String, dynamic> row) {
    final restaurant = row['restaurants'] as Map<String, dynamic>?;
    return FoodItem(
      id: row['id'] as String,
      name: row['name'] as String,
      restaurantId: row['restaurant_id'] as String,
      restaurantName: restaurant?['name'] as String? ?? '',
      categoryId: row['category_id'] as String,
      description: row['description'] as String,
      imageUrl: row['image_url'] as String,
      priceCents: row['price_cents'] as int,
      rating: (row['rating'] as num).toDouble(),
      deliveryMinutes: row['delivery_minutes'] as int,
      deliveryFeeCents: restaurant?['delivery_fee_cents'] as int? ?? 0,
      sizes: [
        for (final s in row['sizes'] as List? ?? const [])
          FoodSize(
            (s as Map<String, dynamic>)['inches'] as int,
            extraCents: s['extra_cents'] as int? ?? 0,
          ),
      ],
      ingredients: [
        for (final i in row['ingredients'] as List? ?? const [])
          Ingredient(
            (i as Map<String, dynamic>)['name'] as String,
            i['emoji'] as String? ?? '',
            isAllergen: i['allergen'] as bool? ?? false,
          ),
      ],
    );
  }
}
