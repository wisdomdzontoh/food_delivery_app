/*
 * reviews_screen.dart - "User Reviews": rating summary + the user's
 * reviews. New ones come from Rate in My Orders.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/reviews/domain/review.dart';
import 'package:food_delivery_app/features/reviews/presentation/providers/reviews_controller.dart';
import 'package:food_delivery_app/features/reviews/presentation/widgets/review_card.dart';
import 'package:food_delivery_app/features/reviews/presentation/widgets/star_row.dart';

/*
 * ReviewsScreen - delete asks for confirmation first.
 **/
class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Review r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete review?'),
        content: Text('Your review of ${r.restaurantName} will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(reviewsProvider.notifier).delete(r.id);
    } catch (error) {
      if (context.mounted) {
        AppSnackBar.show(context, AppException.messageFor(error));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'My Reviews'),
            Expanded(
              child: AsyncValueView<List<Review>>(
                value: ref.watch(reviewsProvider),
                onRetry: () => ref.invalidate(reviewsProvider),
                data: (reviews) => reviews.isEmpty
                  ? EmptyState(
                      icon: Icons.rate_review_outlined,
                      title: 'No reviews yet',
                      message: 'Rate a delivered order from My Orders.',
                      actionLabel: 'MY ORDERS',
                      onAction: () => Navigator.of(
                        context,
                      ).pushReplacementNamed(AppRoutes.orders),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      children: [
                        _Summary(reviews: reviews),
                        const SizedBox(height: AppSizes.lg),
                        for (final r in reviews)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.md),
                            child: ReviewCard(
                              key: ValueKey(r.id),
                              review: r,
                              onDelete: () => _delete(context, ref, r),
                            ),
                          ),
                      ],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _Summary - average score and a bar per star level.
 **/
class _Summary extends StatelessWidget {
  const _Summary({required this.reviews});

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final total = reviews.length;
    final average = reviews.fold<int>(0, (sum, r) => sum + r.stars) / total;
    int count(int stars) => reviews.where((r) => r.stars == stars).length;

    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: BorderRadius.circular(AppSizes.radiusSheet),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                average.toStringAsFixed(1),
                style: AppTextStyles.priceLarge.copyWith(
                  color: AppColors.white,
                ),
              ),
              StarRow(stars: average.round()),
              const SizedBox(height: AppSizes.xs),
              Text(
                '$total review${total == 1 ? '' : 's'}',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textOnDark,
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSizes.lg),
          Expanded(
            child: Column(
              children: [
                for (var s = 5; s >= 1; s--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: AppSizes.md,
                          child: Text(
                            '$s',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textOnDark,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value: count(s) / total,
                              minHeight: AppSizes.xs + 2,
                              color: AppColors.primary,
                              backgroundColor: AppColors.white.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
