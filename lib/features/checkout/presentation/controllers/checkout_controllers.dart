/*
 * checkout_controllers.dart - payment method choice, saved cards,
 * adding a card, and placing the order.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:food_delivery_app/features/auth/presentation/providers/session_provider.dart';
import 'package:food_delivery_app/features/checkout/data/supabase_payment_repository.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/orders/data/supabase_orders_repository.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';
import 'package:food_delivery_app/features/orders/presentation/providers/orders_providers.dart';
import 'package:food_delivery_app/features/profile/presentation/providers/profile_providers.dart';

final paymentMethodProvider =
    NotifierProvider<PaymentMethodSelection, PaymentMethodType>(
      PaymentMethodSelection.new,
    );

final savedCardsProvider =
    AsyncNotifierProvider<SavedCardsController, List<SavedCard>>(
      SavedCardsController.new,
    );

final addCardProvider =
    AsyncNotifierProvider.autoDispose<AddCardController, void>(
      AddCardController.new,
    );

final removeCardProvider =
    AsyncNotifierProvider.autoDispose<RemoveCardController, void>(
      RemoveCardController.new,
    );

final placeOrderProvider =
    AsyncNotifierProvider.autoDispose<PlaceOrderController, void>(
      PlaceOrderController.new,
    );

/*
 * PaymentMethodSelection - the highlighted method tile.
 **/
class PaymentMethodSelection extends Notifier<PaymentMethodType> {
  @override
  PaymentMethodType build() => PaymentMethodType.mastercard;

  void select(PaymentMethodType method) => state = method;
}

/*
 * SavedCardsController - cards on file; [append] after adding one.
 **/
class SavedCardsController extends AsyncNotifier<List<SavedCard>> {
  @override
  Future<List<SavedCard>> build() {
    ref.watch(sessionUserIdProvider);
    return ref.read(paymentRepositoryProvider).savedCards();
  }

  void append(SavedCard card) =>
      state = AsyncData([...state.value ?? const [], card]);

  void drop(String cardId) => state = AsyncData([
    for (final c in state.value ?? const <SavedCard>[])
      if (c.id != cardId) c,
  ]);
}

/*
 * RemoveCardController - deletes on the server, then from the list.
 **/
class RemoveCardController extends AsyncActionNotifier {
  Future<bool> remove(String cardId) {
    return run(() async {
      final cards = ref.read(savedCardsProvider.notifier);
      await ref.read(paymentRepositoryProvider).removeCard(cardId);
      cards.drop(cardId);
    });
  }
}

/*
 * AddCardController - saves the card, then selects its brand so the
 * Payment screen shows it straight away.
 **/
class AddCardController extends AsyncActionNotifier {
  Future<bool> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvc,
  }) {
    return run(() async {
      final cards = ref.read(savedCardsProvider.notifier);
      final method = ref.read(paymentMethodProvider.notifier);
      final card = await ref.read(paymentRepositoryProvider).addCard(
        holderName: holderName,
        number: number,
        expiry: expiry,
        cvc: cvc,
      );
      cards.append(card);
      method.select(card.brand);
    });
  }
}

/*
 * PlaceOrderController - one server call validates prices, charges and
 * creates the order; the cart is only cleared once it succeeds.
 **/
class PlaceOrderController extends AsyncActionNotifier {
  Order? _placed;

  /*
   * placeOrder - returns the new order, or null on failure (the
   * error is in state for the screen's snack bar).
   **/
  Future<Order?> placeOrder() async {
    final ok = await run(() async {
      final items = ref.read(cartProvider);
      final totals = ref.read(cartTotalsProvider);
      final address = ref.read(selectedAddressProvider);
      final method = ref.read(paymentMethodProvider);
      final cart = ref.read(cartProvider.notifier);
      final orders = ref.read(ordersRepositoryProvider);
      if (address == null) {
        throw const AppException('Please choose a delivery address.');
      }
      final cards = ref.read(savedCardsProvider).value ?? const [];
      final card = cards.where((c) => c.brand == method).lastOrNull;

      if (method.isCard && card == null) {
        throw const AppException('Please add a card first.');
      }
      _placed = await orders.placeOrder(
        items: items,
        expectedTotalCents: totals.totalCents,
        address: address,
        method: method,
        cardId: card?.id,
      );
      cart.clear();
    });
    if (ok && ref.mounted) ref.invalidate(ordersProvider);
    return ok ? _placed : null;
  }
}
