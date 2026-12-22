/*
 * category.dart - a food category ("Burger", "Pizza").
 **/

/*
 * FoodCategory - named FoodCategory (not Category) to avoid clashing
 * with Flutter's own `Category` annotation. Immutable value object.
 **/
class FoodCategory {
  const FoodCategory({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.startingPriceCents,
  });

  // Id of the virtual "All" chip: no filtering.
  static const String allId = 'all';

  final String id;
  final String name;
  final String imageUrl;
  final int startingPriceCents;

  bool get isAll => id == allId;
}
