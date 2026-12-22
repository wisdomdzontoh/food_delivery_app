/*
 * demo_payment_repository.dart - in-memory saved cards (tests).
 **/
import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_repository.dart';

/*
 * DemoPaymentRepository - starts with one saved Mastercard.
 **/
class DemoPaymentRepository implements PaymentRepository {
  DemoPaymentRepository({this.delay = AppDurations.demoNetworkDelay});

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
  }
}
