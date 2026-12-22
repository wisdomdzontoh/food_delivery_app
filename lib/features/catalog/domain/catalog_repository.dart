/*
 * catalog_repository.dart - contract for reading categories,
 * restaurants and dishes. The demo implementation serves local data;
 * the backend implementation will call the API with the same methods.
 **/
import 'package:food_delivery_app/features/catalog/domain/category.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * SearchResults - restaurants and dishes matching one query.
 **/
class SearchResults {
  const SearchResults({required this.restaurants, required this.foods});

  final List<Restaurant> restaurants;
  final List<FoodItem> foods;

  bool get isEmpty => restaurants.isEmpty && foods.isEmpty;
}

/*
 * CatalogRepository - throws AppException subclasses on failure.
 * A null [categoryId] (or FoodCategory.allId) means "all categories".
 **/
abstract interface class CatalogRepository {
  Future<List<FoodCategory>> categories();

  Future<List<Restaurant>> restaurants({String? categoryId});

  Future<Restaurant> restaurant(String id);

  Future<List<FoodItem>> foods({String? categoryId, String? restaurantId});

  Future<FoodItem> food(String id);

  Future<List<FoodItem>> popularFoods();

  Future<SearchResults> search(String query);
}
