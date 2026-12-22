/*
 * social_login_buttons.dart - "Or" divider plus the Facebook, Twitter
 * and Apple round buttons from Figma.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';

/*
 * SocialProvider - the sign-in providers shown. An enum with fields:
 * each value carries its label and icon.
 **/
enum SocialProvider {
  facebook('Facebook', AppAssets.socialFacebook),
  twitter('Twitter', AppAssets.socialTwitter),
  apple('Apple', AppAssets.socialApple);

  const SocialProvider(this.label, this.iconAsset);

  final String label;
  final String iconAsset;
}

/*
 * SocialLoginButtons - reports taps through [onPressed]; the screen
 * decides what each provider does.
 **/
class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({super.key, required this.onPressed});

  final ValueChanged<SocialProvider> onPressed;

  /*
   * build - "Or" then a centred row of circular icon buttons.
   **/
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Or', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSizes.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSizes.xl,
          children: [
            for (final provider in SocialProvider.values)
              _SocialButton(
                provider: provider,
                onPressed: () => onPressed(provider),
              ),
          ],
        ),
      ],
    );
  }
}

/*
 * _SocialButton - one 62 px circle; InkWell gives the ripple and
 * customBorder clips it to the circle.
 **/
class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.provider, required this.onPressed});

  final SocialProvider provider;
  final VoidCallback onPressed;

  /*
   * build - Semantics labels the icon-only button for screen readers.
   **/
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Continue with ${provider.label}',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SvgPicture.asset(
            provider.iconAsset,
            width: AppSizes.socialButton,
            height: AppSizes.socialButton,
          ),
        ),
      ),
    );
  }
}
