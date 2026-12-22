/*
 * cart_screen.dart - "My Cart" / "Edit Cart": dark item list and a
 * white checkout panel with address and total.
 **/
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:food_delivery_app/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:food_delivery_app/features/cart/presentation/widgets/price_breakdown_sheet.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';

/*
 * CartScreen - [_editing] toggles remove buttons (EDIT ITEMS / DONE).
 **/
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(cartProvider);
    final cart = ref.read(cartProvider.notifier);

    // Light status-bar icons on the dark background.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.dark,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.screenPadding - AppSizes.xs,
                  AppSizes.sm,
                  AppSizes.screenPadding - AppSizes.sm,
                  AppSizes.sm,
                ),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      background: AppColors.white.withValues(alpha: 0.12),
                      foreground: AppColors.white,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Text(
                        'Cart',
                        style: AppTextStyles.appBarTitle.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    if (items.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(() => _editing = !_editing),
                        child: Text(
                          _editing ? 'DONE' : 'EDIT ITEMS',
                          style: AppTextStyles.body.copyWith(
                            color: _editing
                                ? AppColors.success
                                : AppColors.primary,
                            decoration: _editing
                                ? null
                                : TextDecoration.underline,
                            decorationColor: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const _EmptyCart()
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSizes.xl),
                      itemBuilder: (_, i) {
                        final item = items[i];
                        return CartItemTile(
                          key: ValueKey(item.key),
                          item: item,
                          editing: _editing,
                          onQuantityChanged: (q) =>
                              cart.setQuantity(item.key, q),
                          onRemove: () => cart.remove(item.key),
                        );
                      },
                    ),
            ),
            if (items.isNotEmpty) const _CheckoutPanel(),
          ],
        ),
      ),
    );
  }
}

/*
 * _EmptyCart - shown on the dark background.
 **/
class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: AppSizes.xxxl,
              color: AppColors.textHint,
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              'Your cart is empty',
              style: AppTextStyles.sectionTitle.copyWith(
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              'Add something tasty to get started.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Browse food', style: AppTextStyles.link),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _CheckoutPanel - address, total, PLACE ORDER.
 **/
class _CheckoutPanel extends ConsumerWidget {
  const _CheckoutPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(cartTotalsProvider);
    final address = ref.watch(selectedAddressProvider);
    final navigator = Navigator.of(context);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.bottomPanelRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            AppSizes.md,
            AppSizes.screenPadding,
            AppSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('DELIVERY ADDRESS', style: AppTextStyles.label),
                  ),
                  TextButton(
                    onPressed: () => navigator.pushNamed(AppRoutes.addresses),
                    child: Text(
                      'EDIT',
                      style: AppTextStyles.link.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md + 4,
                  vertical: AppSizes.lg,
                ),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  address?.line ?? 'Add a delivery address',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textHeading.withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              Row(
                children: [
                  Text(
                    'TOTAL:',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textHint,
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Text(
                      Formatters.money(totals.totalCents),
                      style: AppTextStyles.priceLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () => PriceBreakdownSheet.show(context, totals),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Breakdown',
                          style: AppTextStyles.link.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textHint,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              PrimaryButton(
                label: 'Place order',
                onPressed: address == null
                    ? null
                    : () => navigator.pushNamed(AppRoutes.payment),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
