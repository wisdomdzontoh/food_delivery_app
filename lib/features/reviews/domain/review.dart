/*
 * review.dart - a rating the user left for a restaurant order.
 **/

/*
 * Review - [reply] is the restaurant's public answer, if any.
 **/
class Review {
  const Review({
    required this.id,
    required this.orderId,
    required this.restaurantName,
    required this.imageUrl,
    required this.stars,
    required this.comment,
    required this.createdAt,
    this.reply,
  });

  final String id;
  final String orderId;
  final String restaurantName;
  final String imageUrl;
  final int stars;
  final String comment;
  final DateTime createdAt;
  final String? reply;
}
