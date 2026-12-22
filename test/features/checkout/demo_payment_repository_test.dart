/*
 * demo_payment_repository_test.dart - saved card add / remove.
 **/
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/features/checkout/data/demo_payment_repository.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';

/*
 * main - zero delay keeps the test instant.
 **/
void main() {
  test('added card can be removed again', () async {
    final repo = DemoPaymentRepository(delay: Duration.zero);
    final card = await repo.addCard(
      holderName: 'Test User',
      number: '4242 4242 4242 4242',
      expiry: '12/2030',
      cvc: '123',
    );

    expect(card.brand, PaymentMethodType.visa);
    expect(card.last4, '4242');
    expect((await repo.savedCards()).map((c) => c.id), contains(card.id));

    await repo.removeCard(card.id);
    expect((await repo.savedCards()).map((c) => c.id), isNot(contains(card.id)));
  });
}
