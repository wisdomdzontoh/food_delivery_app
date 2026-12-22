/*
 * filter_options.dart - what the user picked in the Filter dialog.
 **/
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * DeliveryTime - the three delivery-time choices from Figma.
 **/
enum DeliveryTime {
  fast('10-15 min', 15),
  normal('20 min', 20),
  relaxed('30 min', 30);

  const DeliveryTime(this.label, this.maxMinutes);

  final String label;
  final int maxMinutes;
}

/*
 * FilterOptions - immutable; copyWith builds the next value as the
 * user taps. null fields mean "any". The matches* methods keep the
 * filtering rules in the domain (unit-testable, no widgets involved).
 **/
class FilterOptions {
  const FilterOptions({
    this.offers = const {},
    this.deliveryTime,
    this.priceTier,
    this.minRating,
  });

  static const FilterOptions none = FilterOptions();

  final Set<ServiceOffer> offers;
  final DeliveryTime? deliveryTime;
  final int? priceTier;
  final int? minRating;

  bool get isEmpty =>
      offers.isEmpty &&
      deliveryTime == null &&
      priceTier == null &&
      minRating == null;

  /*
   * copyWith - the clear* flags allow resetting a field to null.
   **/
  FilterOptions copyWith({
    Set<ServiceOffer>? offers,
    DeliveryTime? deliveryTime,
    bool clearDeliveryTime = false,
    int? priceTier,
    bool clearPriceTier = false,
    int? minRating,
    bool clearMinRating = false,
  }) {
    return FilterOptions(
      offers: offers ?? this.offers,
      deliveryTime:
          clearDeliveryTime ? null : (deliveryTime ?? this.deliveryTime),
      priceTier: clearPriceTier ? null : (priceTier ?? this.priceTier),
      minRating: clearMinRating ? null : (minRating ?? this.minRating),
    );
  }

  /*
   * matchesRestaurant - every chosen criterion must hold.
   **/
  bool matchesRestaurant(Restaurant restaurant) {
    return restaurant.offers.containsAll(offers) &&
        (deliveryTime == null ||
            restaurant.deliveryMinutes <= deliveryTime!.maxMinutes) &&
        (priceTier == null || restaurant.priceTier == priceTier) &&
        (minRating == null || restaurant.rating >= minRating!);
  }

  /*
   * matchesFood - offers do not apply to single dishes.
   **/
  bool matchesFood(FoodItem food) {
    return (deliveryTime == null ||
            food.deliveryMinutes <= deliveryTime!.maxMinutes) &&
        (priceTier == null || food.priceTier == priceTier) &&
        (minRating == null || food.rating >= minRating!);
  }
}
