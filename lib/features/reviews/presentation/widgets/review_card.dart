/*
 * review_card.dart - one review: photo, restaurant, stars, comment and
 * the restaurant's reply.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/reviews/domain/review.dart';
import 'package:food_delivery_app/features/reviews/presentation/widgets/star_row.dart';

/*
 * ReviewCard - [onDelete] shows a trash button.
 **/
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review, required this.onDelete});

  final Review review;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final r = review;
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppNetworkImage(
                url: r.imageUrl,
                width: AppSizes.avatarMd,
                height: AppSizes.avatarMd,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              const SizedBox(width: AppSizes.md - 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.restaurantName, style: AppTextStyles.cardTitle),
                    const SizedBox(height: AppSizes.xs),
                    Row(
                      children: [
                        StarRow(stars: r.stars),
                        const SizedBox(width: AppSizes.sm),
                        Flexible(
                          child: Text(
                            '#${r.orderId} · ${Formatters.shortDateTime(r.createdAt)}',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label.copyWith(
                              fontSize: 12,
                              color: AppColors.textHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete review',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                color: AppColors.textHint,
              ),
            ],
          ),
          if (r.comment.isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm + 2),
            Text(
              r.comment,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textBody,
                height: 1.5,
              ),
            ),
          ],
          if (r.reply != null) ...[
            const SizedBox(height: AppSizes.sm + 2),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.sm + 4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: const Border(
                  left: BorderSide(color: AppColors.primary, width: 3),
                ),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Restaurant reply: ',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.textHeading,
                      ),
                    ),
                    TextSpan(text: r.reply),
                  ],
                ),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textBody,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
