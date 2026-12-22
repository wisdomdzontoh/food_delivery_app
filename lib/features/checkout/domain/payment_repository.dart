/*
 * payment_repository.dart - contract for cards and charging.
 * The real implementation will tokenise cards with a provider SDK
 * (e.g. Stripe) so raw card numbers never reach our server.
 **/
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';

/*
 * PaymentException-style failures are thrown as AppException.
 **/
abstract interface class PaymentRepository {
  Future<List<SavedCard>> savedCards();

  Future<SavedCard> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvc,
  });

  Future<void> removeCard(String cardId);

  // [cardId] is required for card methods, ignored for cash/PayPal.
  Future<void> charge({
    required PaymentMethodType method,
    required int amountCents,
    String? cardId,
  });
}
