/*
 * payment_repository.dart - contract for saved cards. Charging happens
 * on the server inside place_order (see OrdersRepository), so payment
 * and order creation succeed or fail together.
 * Production: tokenise cards with a provider SDK (e.g. Stripe) so raw
 * card numbers never reach our server.
 **/
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';

/*
 * PaymentException-style failures are thrown as AppException.
 **/
abstract interface class PaymentRepository {
  // Like Stripe's test card: saving works, paying is declined.
  static const String declineTestCard = '4000000000000002';

  Future<List<SavedCard>> savedCards();

  Future<SavedCard> addCard({
    required String holderName,
    required String number,
    required String expiry,
    required String cvc,
  });

  Future<void> removeCard(String cardId);
}
