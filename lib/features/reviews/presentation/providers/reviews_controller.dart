/*
 * reviews_controller.dart - the user's reviews from the server.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/auth/presentation/providers/session_provider.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/reviews/data/supabase_reviews_repository.dart';
import 'package:food_delivery_app/features/reviews/domain/review.dart';

final reviewsProvider = AsyncNotifierProvider<ReviewsController, List<Review>>(
  ReviewsController.new,
);

/*
 * ReviewsController - writes then reloads (the server adds replies).
 * Methods throw AppException; callers show the message.
 **/
class ReviewsController extends AsyncNotifier<List<Review>> {
  @override
  Future<List<Review>> build() {
    ref.watch(sessionUserIdProvider);
    return ref.read(reviewsRepositoryProvider).fetch();
  }

  Future<void> addForOrder(Order order, int stars, String comment) async {
    final repo = ref.read(reviewsRepositoryProvider);
    await repo.rate(order, stars, comment);
    final fresh = await repo.fetch();
    if (ref.mounted) state = AsyncData(fresh);
  }

  /*
   * delete - optimistic; restores the list if the server refuses.
   **/
  Future<void> delete(String id) async {
    final previous = state.value ?? const <Review>[];
    state = AsyncData([for (final r in previous) if (r.id != id) r]);
    try {
      await ref.read(reviewsRepositoryProvider).delete(id);
    } catch (error, stack) {
      state = AsyncData(previous);
      Error.throwWithStackTrace(error, stack);
    }
  }
}
