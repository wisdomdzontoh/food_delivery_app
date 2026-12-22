/*
 * home_top_bar.dart - menu button, "DELIVER TO" address, cart button.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/cart/presentation/widgets/cart_button.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';

/*
 * HomeTopBar - the address opens My Address, where the user picks
 * which saved address to deliver to.
 **/
class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(selectedAddressProvider);
    final navigator = Navigator.of(context);

    return Row(
      children: [
        IconButton(
          tooltip: 'Profile and settings',
          padding: EdgeInsets.zero,
          onPressed: () => navigator.pushNamed(AppRoutes.profile),
          icon: SvgPicture.asset(
            AppAssets.iconMenu,
            width: AppSizes.iconButton,
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            onTap: () => navigator.pushNamed(AppRoutes.addresses),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DELIVER TO',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address?.line ?? 'Add a delivery address',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textBody,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      // Figma exports the caret pointing up; flip it.
                      RotatedBox(
                        quarterTurns: 2,
                        child: SvgPicture.asset(AppAssets.iconCaretUp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        const CartButton(),
      ],
    );
  }
}
