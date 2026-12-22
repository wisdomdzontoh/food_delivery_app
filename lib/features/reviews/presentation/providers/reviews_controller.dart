/*
 * reviews_controller.dart - the user's reviews (newest first).
 * Seeded with samples; ratings from My Orders are added here. The
 * backend will persist them and return restaurant replies.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/utils/image_urls.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/reviews/domain/review.dart';

final reviewsProvider = NotifierProvider<ReviewsController, List<Review>>(
  ReviewsController.new,
);

/*
 * ReviewsController - add / delete.
 **/
class ReviewsController extends Notifier<List<Review>> {
  @override
  List<Review> build() {
    final now = DateTime.now();
    String img(String id) => ImageUrls.unsplash(id, width: 300);
    return [
      Review(
        id: 'rv1',
        orderId: '198820',
        restaurantName: 'Sakura Sushi Bar',
        imageUrl: img('photo-1563612116625-3012372fccce'),
        stars: 5,
        comment: 'Super fresh salmon and it arrived perfectly packed. '
            'Will definitely order again!',
        createdAt: now.subtract(const Duration(days: 3)),
        reply: 'Thank you! See you next time \u{1F363}',
      ),
      Review(
        id: 'rv2',
        orderId: '242432',
        restaurantName: 'Rose Garden',
        imageUrl: img('photo-1619810816144-68dbc1f695e8'),
        stars: 4,
        comment: 'Great burgers, fries were a little cold.',
        createdAt: now.subtract(const Duration(days: 9)),
      ),
    ];
  }

  /*
   * addForOrder - one review per order: rating again replaces it.
   **/
  void addForOrder(Order order, int stars, String comment) {
    final review = Review(
      id: 'rv-${order.id}',
      orderId: order.id,
      restaurantName: order.restaurantName,
      imageUrl: order.imageUrl,
      stars: stars,
      comment: comment.trim(),
      createdAt: DateTime.now(),
    );
    state = [review, for (final r in state) if (r.orderId != order.id) r];
  }

  void delete(String id) => state = [for (final r in state) if (r.id != id) r];
}
