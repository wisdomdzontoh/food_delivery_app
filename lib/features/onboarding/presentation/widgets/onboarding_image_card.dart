/*
 * onboarding_image_card.dart - rounded photo card with a tilted pale
 * card behind it, reacting to how far its page is swiped.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_shadows.dart';

/*
 * OnboardingImageCard - [pageOffset] is 0 when the page is centred and
 * +/-1 when it is a full page away; it drives scale and tilt.
 **/
class OnboardingImageCard extends StatelessWidget {
  const OnboardingImageCard({
    super.key,
    required this.imagePath,
    required this.semanticLabel,
    this.pageOffset = 0,
  });

  final String imagePath;
  final String semanticLabel;
  final double pageOffset;

  // How strongly swiping shrinks the card and swings the back card.
  static const double _scaleFactor = 0.12;
  static const double _swingFactor = 0.12;

  /*
   * build - Stack paints back card first, photo on top.
   * Transform changes painting only, not layout, so it is cheap.
   **/
  @override
  Widget build(BuildContext context) {
    final distance = pageOffset.abs().clamp(0.0, 1.0);
    const radius = BorderRadius.all(Radius.circular(AppSizes.radiusSheet));

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppSizes.onboardingImageMaxWidth,
      ),
      child: AspectRatio(
        aspectRatio: AppSizes.onboardingImageAspect,
        child: Transform.scale(
          scale: 1 - _scaleFactor * distance,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Transform.rotate(
                  angle: AppSizes.onboardingBackCardTilt +
                      _swingFactor * pageOffset,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primaryPale,
                      borderRadius: radius,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    borderRadius: radius,
                    boxShadow: AppShadows.card,
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      semanticLabel: semanticLabel,
                      // Never show a broken-image glyph to users.
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: AppColors.primaryPale),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
