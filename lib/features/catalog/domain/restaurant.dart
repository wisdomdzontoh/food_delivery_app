/*
 * restaurant.dart - a restaurant as the UI needs it.
 **/

/*
 * ServiceOffer - extras a restaurant offers; used by the Filter.
 **/
enum ServiceOffer {
  delivery('Delivery'),
  pickUp('Pick Up'),
  offer('Offer'),
  onlinePayment('Online payment available');

  const ServiceOffer(this.label);

  final String label;
}

/*
 * Restaurant - immutable; [imageUrls] feed the header carousel (first
 * one is the cover). [priceTier] 1..3 matches the "$ / $$ / $$$" filter.
 **/
class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.tags,
    required this.description,
    required this.imageUrls,
    required this.rating,
    required this.deliveryFeeCents,
    required this.deliveryMinutes,
    required this.categoryIds,
    required this.priceTier,
    required this.offers,
  });

  final String id;
  final String name;
  final List<String> tags;
  final String description;
  final List<String> imageUrls;
  final double rating;
  final int deliveryFeeCents;
  final int deliveryMinutes;
  final List<String> categoryIds;
  final int priceTier;
  final Set<ServiceOffer> offers;

  String get coverUrl => imageUrls.first;

  // "Burger - Chicken - Rice - Wings" as in Figma.
  String get tagLine => tags.join(' - ');
}
