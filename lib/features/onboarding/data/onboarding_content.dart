/*
 * onboarding_content.dart - the four onboarding pages.
 * Titles follow Figma; page 2 got its own title and every page its own
 * description (the design repeats placeholder copy).
 **/
import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/features/onboarding/domain/onboarding_item.dart';

/*
 * onboardingItems - pages in display order (Onboarding_01 .. _04).
 **/
const List<OnboardingItem> onboardingItems = [
  OnboardingItem(
    title: 'All your favorites',
    description: 'Get all your loved foods in one place, '
        'you just place the order we do the rest',
    imagePath: AppAssets.onboardingFavorites,
    imageDescription: 'A long table filled with shared dishes',
  ),
  OnboardingItem(
    title: 'Fresh, hot and fast',
    description: 'Every meal is cooked to order and rushed '
        'to your door while it is still hot',
    imagePath: AppAssets.onboardingBurger,
    imageDescription: 'Close-up of a cheeseburger with bacon',
  ),
  OnboardingItem(
    title: 'Order from chosen chef',
    description: 'Pick the chefs you love and enjoy their '
        'signature dishes wherever you are',
    imagePath: AppAssets.onboardingChef,
    imageDescription: 'A chef cooking with a flaming wok',
  ),
  OnboardingItem(
    title: 'Free delivery offers',
    description: 'Enjoy free delivery from your favorite '
        'restaurants with exclusive weekly offers',
    imagePath: AppAssets.onboardingDelivery,
    imageDescription: 'A delivery rider on a red scooter at night',
  ),
];
