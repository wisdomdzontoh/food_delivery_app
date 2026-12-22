/*
 * onboarding_page.dart - the swipeable part of one onboarding page:
 * photo card, headline and description.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/features/onboarding/domain/onboarding_item.dart';
import 'package:food_delivery_app/features/onboarding/presentation/widgets/onboarding_image_card.dart';

/*
 * OnboardingPage - lays out one OnboardingItem, aligned to the bottom
 * so the text always sits just above the page dots.
 **/
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.item,
    this.pageOffset = 0,
  });

  final OnboardingItem item;
  final double pageOffset;

  /*
   * build - Flexible lets the card shrink on short phones instead of
   * overflowing; text fades out faster than the card as you swipe.
   **/
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textOpacity = (1 - pageOffset.abs() * 1.5).clamp(0.0, 1.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: OnboardingImageCard(
            imagePath: item.imagePath,
            semanticLabel: item.imageDescription,
            pageOffset: pageOffset,
          ),
        ),
        const SizedBox(height: AppSizes.xxl),
        Opacity(
          opacity: textOpacity,
          child: Column(
            children: [
              Text(
                item.title,
                style: textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.md),
              Text(
                item.description,
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
