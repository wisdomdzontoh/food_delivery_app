/*
 * payment_methods_screen.dart - manage saved cards from Profile
 * (no order is placed here; checkout has its own Payment screen).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/async_value_view.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/checkout/presentation/controllers/checkout_controllers.dart';
import 'package:food_delivery_app/features/checkout/presentation/screens/add_card_screen.dart';
import 'package:food_delivery_app/features/checkout/presentation/widgets/brand_logo.dart';
import 'package:food_delivery_app/features/checkout/presentation/widgets/card_visual.dart';

/*
 * PaymentMethodsScreen - cards list + the always-available methods.
 **/
class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  /*
   * _remove - confirm, then delete.
   **/
  Future<void> _remove(BuildContext context, WidgetRef ref, SavedCard c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove card?'),
        content: Text('${c.brand.label} ending in ${c.last4} will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Remove',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final removed = await ref.read(removeCardProvider.notifier).remove(c.id);
    if (removed && context.mounted) AppSnackBar.show(context, 'Card removed');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(removeCardProvider, context);
    final removing = ref.watch(removeCardProvider).isLoading;
    void addCard() => Navigator.of(
      context,
    ).pushNamed(AppRoutes.addCard, arguments: AddCardPurpose.save);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'Payment Methods'),
            if (removing) const LinearProgressIndicator(),
            Expanded(
              child: AsyncValueView<List<SavedCard>>(
                value: ref.watch(savedCardsProvider),
                onRetry: () => ref.invalidate(savedCardsProvider),
                data: (cards) => ListView(
                  padding: const EdgeInsets.all(AppSizes.screenPadding),
                  children: [
                    const Text('SAVED CARDS', style: AppTextStyles.label),
                    const SizedBox(height: AppSizes.md),
                    if (cards.isEmpty)
                      EmptyState(
                        icon: Icons.credit_card_off_outlined,
                        title: 'No saved cards',
                        message: 'Save a card for faster checkout.',
                        actionLabel: 'ADD CARD',
                        onAction: addCard,
                      ),
                    for (final c in cards) ...[
                      CardVisual(card: c),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: removing
                              ? null
                              : () => _remove(context, ref, c),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),
                    ],
                    const SizedBox(height: AppSizes.md),
                    const Text('ALSO AVAILABLE', style: AppTextStyles.label),
                    const SizedBox(height: AppSizes.md),
                    const _OtherMethod(
                      method: PaymentMethodType.cash,
                      note: 'Pay the courier when your food arrives.',
                    ),
                    const SizedBox(height: AppSizes.sm + 2),
                    const _OtherMethod(
                      method: PaymentMethodType.paypal,
                      note: 'Sign in to PayPal at checkout.',
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: PrimaryButton(label: 'Add new card', onPressed: addCard),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _OtherMethod - info row for methods with nothing to save.
 **/
class _OtherMethod extends StatelessWidget {
  const _OtherMethod({required this.method, required this.note});

  final PaymentMethodType method;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.avatarSm + AppSizes.md,
            child: Center(child: BrandLogo(method: method)),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(method.label, style: AppTextStyles.cardTitle),
                Text(
                  note,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
