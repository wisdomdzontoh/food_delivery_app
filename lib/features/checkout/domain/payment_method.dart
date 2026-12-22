/*
 * payment_method.dart - how the user pays, and saved cards.
 **/

/*
 * PaymentMethodType - the four options on the Payment screen.
 **/
enum PaymentMethodType {
  cash('Cash'),
  visa('Visa'),
  mastercard('Mastercard'),
  paypal('PayPal');

  const PaymentMethodType(this.label);

  final String label;

  // Card brands need a saved card before paying.
  bool get isCard =>
      this == PaymentMethodType.visa || this == PaymentMethodType.mastercard;
}

/*
 * SavedCard - only the last 4 digits are ever stored on the device;
 * the full number goes straight to the payment provider (PCI rule).
 **/
class SavedCard {
  const SavedCard({
    required this.id,
    required this.brand,
    required this.holderName,
    required this.last4,
    required this.expiry,
  });

  final String id;
  final PaymentMethodType brand;
  final String holderName;
  final String last4;
  final String expiry; // "MM/YYYY"
}
