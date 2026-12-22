/*
 * add_card_screen.dart - card form. From checkout it saves the card
 * and pays; from Payment Methods it only saves.
 **/
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/utils/input_formatters.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/app_text_field.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/checkout/presentation/controllers/checkout_controllers.dart';

/*
 * AddCardPurpose - passed as the route argument.
 **/
enum AddCardPurpose { checkout, save }

/*
 * AddCardScreen - AutofillGroup lets the OS offer saved cards.
 **/
class AddCardScreen extends ConsumerStatefulWidget {
  const AddCardScreen({super.key, this.purpose = AddCardPurpose.checkout});

  final AddCardPurpose purpose;

  @override
  ConsumerState<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends ConsumerState<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _holder = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvc = TextEditingController();

  @override
  void dispose() {
    for (final c in [_holder, _number, _expiry, _cvc]) {
      c.dispose();
    }
    super.dispose();
  }

  /*
   * _submit - validate, save the card, then pay (checkout) or close.
   **/
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final added = await ref.read(addCardProvider.notifier).addCard(
      holderName: _holder.text,
      number: _number.text,
      expiry: _expiry.text,
      cvc: _cvc.text,
    );
    if (!added || !mounted) return;
    if (widget.purpose == AddCardPurpose.save) {
      AppSnackBar.show(context, 'Card saved');
      Navigator.of(context).pop();
      return;
    }
    final order = await ref.read(placeOrderProvider.notifier).placeOrder();
    if (order == null || !mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.paymentSuccess,
      (route) => route.settings.name == AppRoutes.home,
      arguments: order.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(addCardProvider, context);
    ref.listenForErrors(placeOrderProvider, context);
    final busy =
        ref.watch(addCardProvider).isLoading ||
        ref.watch(placeOrderProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: 'Add Card',
              leading: CircleIconButton(
                icon: Icons.close,
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    children: [
                      AppTextField(
                        label: 'Card holder name',
                        controller: _holder,
                        hintText: 'Vishal Khadok',
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.creditCardName],
                        validator: Validators.notBlank('the name on the card'),
                      ),
                      const SizedBox(height: AppSizes.lg),
                      AppTextField(
                        label: 'Card number',
                        controller: _number,
                        hintText: '2134  _ _ _ _  _ _ _ _',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.creditCardNumber],
                        inputFormatters: const [CardNumberFormatter()],
                        validator: Validators.cardNumber,
                      ),
                      const SizedBox(height: AppSizes.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Expire date',
                              controller: _expiry,
                              hintText: 'mm/yyyy',
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [
                                AutofillHints.creditCardExpirationDate,
                              ],
                              inputFormatters: const [ExpiryDateFormatter()],
                              validator: Validators.expiry,
                            ),
                          ),
                          const SizedBox(width: AppSizes.lg + 3),
                          Expanded(
                            child: AppTextField(
                              label: 'CVC',
                              controller: _cvc,
                              hintText: '***',
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [
                                AutofillHints.creditCardSecurityCode,
                              ],
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              validator: Validators.cvc,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: PrimaryButton(
                label: widget.purpose == AddCardPurpose.save
                    ? 'Save card'
                    : 'Add & make payment',
                isLoading: busy,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
