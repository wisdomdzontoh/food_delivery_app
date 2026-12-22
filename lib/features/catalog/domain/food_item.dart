/*
 * food_item.dart - a dish on a restaurant's menu.
 **/

/*
 * Ingredient - shown as an icon bubble on Food Details.
 * [emoji] stands in for per-ingredient artwork until design delivers
 * icons; [isAllergen] adds the "(Allergy)" note.
 **/
class Ingredient {
  const Ingredient(this.name, this.emoji, {this.isAllergen = false});

  final String name;
  final String emoji;
  final bool isAllergen;
}

/*
 * FoodSize - a size option and what it adds to the base price.
 **/
class FoodSize {
  const FoodSize(this.inches, {this.extraCents = 0});

  final int inches;
  final int extraCents;

  String get label => '$inches\u201D'; // right double quote, as in Figma
}

/*
 * FoodItem - immutable menu item. Restaurant name is copied in so
 * cards do not need a second lookup (the API will embed it too).
 **/
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.restaurantId,
    required this.restaurantName,
    required this.categoryId,
    required this.description,
    required this.imageUrl,
    required this.priceCents,
    required this.rating,
    required this.deliveryMinutes,
    this.deliveryFeeCents = 0,
    this.sizes = const [],
    this.ingredients = const [],
  });

  final String id;
  final String name;
  final String restaurantId;
  final String restaurantName;
  final String categoryId;
  final String description;
  final String imageUrl;
  final int priceCents;
  final double rating;
  final int deliveryMinutes;
  final int deliveryFeeCents;
  final List<FoodSize> sizes;
  final List<Ingredient> ingredients;

  /*
   * priceFor - unit price including the chosen size's surcharge.
   **/
  int priceFor(FoodSize? size) => priceCents + (size?.extraCents ?? 0);

  // Price band for the filter: under $30, under $60, otherwise.
  int get priceTier => priceCents < 3000 ? 1 : (priceCents < 6000 ? 2 : 3);
}
