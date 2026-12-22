/*
 * cart_button.dart - dark round bag button with a live count badge,
 * shown in the top bar of browsing screens.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';

/*
 * CartButton - ConsumerWidget watches only cartCountProvider, so it
 * rebuilds when the count changes, not on every cart edit.
 **/
class CartButton extends ConsumerWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartCountProvider);
    return IconButton(
      tooltip: count == 0 ? 'Cart' : 'Cart, $count items',
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.darkNavy,
        fixedSize: const Size.square(AppSizes.iconButton),
        minimumSize: const Size.square(AppSizes.iconButton),
        padding: EdgeInsets.zero,
      ),
      // Badge (Material 3) floats the count over the icon's corner.
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.primary,
        offset: const Offset(AppSizes.md, -AppSizes.md),
        label: Text(
          count > 99 ? '99+' : '$count',
          style: AppTextStyles.caption.copyWith(color: AppColors.white),
        ),
        child: SvgPicture.asset(
          AppAssets.iconShoppingBag,
          height: AppSizes.lg - AppSizes.xs / 2,
        ),
      ),
    );
  }
}
