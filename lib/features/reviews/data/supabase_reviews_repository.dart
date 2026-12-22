/*
 * supabase_reviews_repository.dart - public.reviews. RLS only allows
 * reviewing your own completed orders.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/reviews/domain/review.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => ReviewsRepository(ref.watch(supabaseClientProvider)),
);

/*
 * ReviewsRepository - newest first.
 **/
class ReviewsRepository {
  const ReviewsRepository(this._client);

  final SupabaseClient _client;

  static const String _columns = '*, restaurants(name, image_urls)';

  Future<List<Review>> fetch() => supabaseGuard(() async {
    final rows = await _client
        .from('reviews')
        .select(_columns)
        .order('created_at', ascending: false);
    return rows.map(_review).toList();
  });

  /*
   * rate - one review per order: rating again replaces it (and clears
   * the restaurant's reply to the old text).
   **/
  Future<void> rate(Order order, int stars, String comment) => supabaseGuard(
    () => _client.from('reviews').upsert({
      'order_id': order.id,
      'restaurant_id': order.restaurantId,
      'stars': stars,
      'comment': comment.trim(),
      'reply': null,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,order_id'),
  );

  Future<void> delete(String id) =>
      supabaseGuard(() => _client.from('reviews').delete().eq('id', id));

  static Review _review(Map<String, dynamic> row) {
    final restaurant = row['restaurants'] as Map<String, dynamic>? ?? const {};
    final images = restaurant['image_urls'] as List? ?? const [];
    return Review(
      id: row['id'] as String,
      orderId: row['order_id'] as String,
      restaurantName: restaurant['name'] as String? ?? '',
      imageUrl: images.isEmpty ? '' : images.first as String,
      stars: row['stars'] as int,
      comment: row['comment'] as String,
      createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
      reply: row['reply'] as String?,
    );
  }
}
