/*
 * onboarding_precache.dart - warms the image cache for onboarding.
 * Decoding a photo takes a few frames; doing it during the splash
 * means pages never pop in blank.
 **/
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/features/onboarding/data/onboarding_content.dart';

/*
 * precacheOnboardingImages - starts decoding every onboarding photo.
 * Fire-and-forget: a failure only means a slower first paint (the card
 * has its own errorBuilder), so it is logged, not raised.
 **/
void precacheOnboardingImages(BuildContext context) {
  for (final item in onboardingItems) {
    precacheImage(
      AssetImage(item.imagePath),
      context,
      onError: (error, _) =>
          debugPrint('Precache failed for ${item.imagePath}: $error'),
    );
  }
}
