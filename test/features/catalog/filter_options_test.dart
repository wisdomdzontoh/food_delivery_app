/*
 * filter_options_test.dart - restaurant filter rules.
 **/
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/features/catalog/domain/filter_options.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

const _restaurant = Restaurant(
  id: 'r',
  name: 'R',
  tags: [],
  description: '',
  imageUrls: [''],
  rating: 4.6,
  deliveryFeeCents: 0,
  deliveryMinutes: 20,
  categoryIds: [],
  priceTier: 2,
  offers: {ServiceOffer.delivery, ServiceOffer.offer},
);

/*
 * main - empty filter matches all; each criterion narrows.
 **/
void main() {
  test('no filters match everything', () {
    expect(FilterOptions.none.isEmpty, isTrue);
    expect(FilterOptions.none.matchesRestaurant(_restaurant), isTrue);
  });

  test('offers must all be present', () {
    const ok = FilterOptions(offers: {ServiceOffer.delivery});
    const missing = FilterOptions(offers: {ServiceOffer.pickUp});
    expect(ok.matchesRestaurant(_restaurant), isTrue);
    expect(missing.matchesRestaurant(_restaurant), isFalse);
  });

  test('delivery time, price and rating narrow the list', () {
    expect(
      const FilterOptions(deliveryTime: DeliveryTime.fast)
          .matchesRestaurant(_restaurant),
      isFalse,
    );
    expect(
      const FilterOptions(priceTier: 2).matchesRestaurant(_restaurant),
      isTrue,
    );
    expect(
      const FilterOptions(minRating: 5).matchesRestaurant(_restaurant),
      isFalse,
    );
  });

  test('copyWith can clear a field', () {
    const options = FilterOptions(priceTier: 3);
    expect(options.copyWith(clearPriceTier: true).priceTier, isNull);
  });
}
