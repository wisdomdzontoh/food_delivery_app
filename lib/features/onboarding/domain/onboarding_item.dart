/*
 * onboarding_item.dart - the data shown on one onboarding page.
 * Domain layer: plain Dart, no Flutter imports, so it is easy to test.
 **/

/*
 * OnboardingItem - immutable value object (all fields final, const ctor).
 * [imageDescription] is read aloud by screen readers.
 **/
class OnboardingItem {
  const OnboardingItem({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.imageDescription,
  });

  final String title;
  final String description;
  final String imagePath;
  final String imageDescription;
}
