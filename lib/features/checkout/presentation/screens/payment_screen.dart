/*
 * payment_screen.dart - pick a payment method and confirm the order.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/checkout/presentation/controllers/checkout_controllers.dart';
import 'package:food_delivery_app/features/checkout/presentation/screens/add_card_screen.dart';
import 'package:food_delivery_app/features/checkout/presentation/widgets/brand_logo.dart';
import 'package:food_delivery_app/features/checkout/presentation/widgets/payment_method_tile.dart';

/*
 * PaymentScreen - card methods list their saved cards (or an empty
 * state with ADD NEW); cash and PayPal need nothing extra.
 **/
class PaymentScreen extends ConsumerWidget {
  const PaymentScreen({super.key});

  /*
   * _pay - on success the stack becomes Home > Success, so Back from
   * the success screen cannot return to an empty checkout.
   **/
  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    final order = await ref.read(placeOrderProvider.notifier).placeOrder();
    if (order == null || !context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.paymentSuccess,
      (route) => route.settings.name == AppRoutes.home,
      arguments: order.id,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(placeOrderProvider, context);
    final method = ref.watch(paymentMethodProvider);
    final cards = ref.watch(savedCardsProvider);
    final total = ref.watch(cartTotalsProvider).totalCents;
    final isPaying = ref.watch(placeOrderProvider).isLoading;
    final methodCards = [
      for (final c in cards.value ?? const <SavedCard>[])
        if (c.brand == method) c,
    ];
    final needsCard = method.isCard && methodCards.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: 'Payment',
              leading: CircleIconButton(
                icon: Icons.close,
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSizes.lg,
                ),
                children: [
                  SizedBox(
                    height: BrandTileSize.height + AppSizes.xl + AppSizes.sm,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.screenPadding,
                      ),
                      itemCount: PaymentMethodType.values.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSizes.md),
                      itemBuilder: (_, i) {
                        final m = PaymentMethodType.values[i];
                        return PaymentMethodTile(
                          method: m,
                          selected: m == method,
                          onTap: () => ref
                              .read(paymentMethodProvider.notifier)
                              .select(m),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.screenPadding,
                    ),
                    child: Column(
                      children: [
                        if (cards.isLoading && !cards.hasValue)
                          const Padding(
                            padding: EdgeInsets.all(AppSizes.lg),
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          )
                        else if (needsCard)
                          _NoCard(method: method)
                        else if (method.isCard)
                          for (final card in methodCards) ...[
                            _CardRow(card: card),
                            const SizedBox(height: AppSizes.md),
                          ]
                        else
                          _NoExtraStep(method: method),
                        if (method.isCard) ...[
                          const SizedBox(height: AppSizes.md),
                          _AddNewButton(
                            onPressed: () => Navigator.of(context).pushNamed(
                              AppRoutes.addCard,
                              arguments: AddCardPurpose.checkout,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                0,
                AppSizes.screenPadding,
                AppSizes.md,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'TOTAL:',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Text(
                        Formatters.money(total),
                        style: AppTextStyles.priceLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),
                  PrimaryButton(
                    label: 'Pay & Confirm',
                    isLoading: isPaying,
                    onPressed: needsCard || total == 0
                        ? null
                        : () => _pay(context, ref),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _CardRow - saved card: brand, masked number.
 **/
class _CardRow extends StatelessWidget {
  const _CardRow({required this.card});

  final SavedCard card;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md + 4),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(card.brand.label, style: AppTextStyles.price),
                const SizedBox(height: AppSizes.sm),
                Row(
                  children: [
                    BrandLogo(method: card.brand, height: AppSizes.md + 2),
                    const SizedBox(width: AppSizes.sm),
                    Text(
                      Formatters.maskedCard(card.last4),
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textBody,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: AppColors.primary),
        ],
      ),
    );
  }
}

/*
 * _NoCard - "No master card added" illustration and hint.
 **/
class _NoCard extends StatelessWidget {
  const _NoCard({required this.method});

  final PaymentMethodType method;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Column(
        children: [
          const _CardIllustration(),
          const SizedBox(height: AppSizes.lg),
          Text(
            'No ${method.label} added',
            style: AppTextStyles.price,
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            'You can add a ${method.label} and\nsave it for later',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.textBody),
          ),
        ],
      ),
    );
  }
}

/*
 * _CardIllustration - an orange card drawn with containers.
 **/
class _CardIllustration extends StatelessWidget {
  const _CardIllustration();

  static const double _width = 200;
  static const double _height = 116;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      height: _height,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.credit_card, color: AppColors.white),
          const Spacer(),
          Container(
            width: _width / 2,
            height: AppSizes.sm,
            color: AppColors.white.withValues(alpha: 0.6),
          ),
          const SizedBox(height: AppSizes.sm),
          Container(
            width: _width / 3,
            height: AppSizes.sm,
            color: AppColors.white.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}

/*
 * _NoExtraStep - cash / PayPal explanation.
 **/
class _NoExtraStep extends StatelessWidget {
  const _NoExtraStep({required this.method});

  final PaymentMethodType method;

  @override
  Widget build(BuildContext context) {
    final text = method == PaymentMethodType.cash
        ? 'Pay the courier in cash when your order arrives.'
        : 'You will confirm the payment in PayPal.';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        children: [
          BrandLogo(method: method),
          const SizedBox(width: AppSizes.md),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}

/*
 * _AddNewButton - outlined "+ ADD NEW".
 **/
class _AddNewButton extends StatelessWidget {
  const _AddNewButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add, color: AppColors.primary),
        label: Text(
          'ADD NEW',
          style: AppTextStyles.button.copyWith(color: AppColors.primary),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          ),
        ),
      ),
    );
  }
}
