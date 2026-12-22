/*
 * demo_payment_repository.dart - fake payments for the demo build.
 * Test card 4000 0000 0000 0002 is declined, like Stripe's test card.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => DemoPaymentRepository(),
);

/*
 * DemoPaymentRepository - starts with one saved Mastercard.
 **/
class DemoPaymentRepository implements PaymentRepository {
  DemoPaymentRepository({this.delay = AppDurations.demoNetworkDelay});

  static const String declinedCard = '4000000000000002';

  final Duration delay;
  final List<SavedCard> _cards = [
    const SavedCard(
      id: 'card-1',
      brand: PaymentMethodType.mastercard,
      holderName: 'Vishal Khadok',
      last4: '4436',
      expiry: '08/2029',
    ),
  ];
  final Set<String> _declinedIds = {};

  @override
  Future<List<SavedCard>> savedCards() async {
    await Future<void>.delayed(delay ~/ 3);
    return List.unmodifiable(_cards);
  }

  /*
   * addCard - brand from the first digit (4 = Visa, else Mastercard).
   **/
  @override
  Future<SavedCard> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvc,
  }) async {
    await Future<void>.delayed(delay);
    final digits = number.replaceAll(' ', '');
    final card = SavedCard(
      id: 'card-${DateTime.now().microsecondsSinceEpoch}',
      brand: digits.startsWith('4')
          ? PaymentMethodType.visa
          : PaymentMethodType.mastercard,
      holderName: holderName.trim(),
      last4: digits.substring(digits.length - 4),
      expiry: expiry,
    );
    if (digits == declinedCard) _declinedIds.add(card.id);
    _cards.add(card);
    return card;
  }

  /*
   * removeCard - unknown ids are ignored (already gone).
   **/
  @override
  Future<void> removeCard(String cardId) async {
    await Future<void>.delayed(delay ~/ 2);
    _cards.removeWhere((c) => c.id == cardId);
    _declinedIds.remove(cardId);
  }

  @override
  Future<void> charge({
    required PaymentMethodType method,
    required int amountCents,
    String? cardId,
  }) async {
    await Future<void>.delayed(delay);
    if (method.isCard && cardId == null) {
      throw const AppException('Please add a card first.');
    }
    if (_declinedIds.contains(cardId)) {
      throw const AppException('Your card was declined. Try another card.');
    }
  }
}
