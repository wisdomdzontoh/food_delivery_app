/*
 * legal_document.dart - Privacy Policy and Terms shown in-app.
 * Placeholder wording: legal must supply the final text before
 * release (it is usually also hosted on the website).
 **/

/*
 * LegalDocument - [sections] are (heading, body) pairs.
 **/
enum LegalDocument {
  privacy('Privacy Policy', [
    (
      'What we collect',
      'Your name, email, phone number, delivery addresses, order history '
          'and, while the app is open, your location to show nearby '
          'restaurants and track deliveries.',
    ),
    (
      'How we use it',
      'To deliver your orders, contact you about them, prevent fraud and '
          'improve the service. Promotional emails are only sent if you '
          'turn them on in Settings.',
    ),
    (
      'Payments',
      'Card details are handled by our payment provider. We only store '
          'the card brand, last four digits and expiry date.',
    ),
    (
      'Your choices',
      'You can edit your details in Profile, turn notifications off in '
          'Settings, and delete your account at any time.',
    ),
  ]),
  terms('Terms of Service', [
    (
      'Using the app',
      'You must be old enough to form a binding contract and give '
          'accurate account information.',
    ),
    (
      'Orders and prices',
      'Restaurants set menu prices. Delivery fees and taxes are shown '
          'before you pay. An order can be canceled until it is picked up.',
    ),
    (
      'Refunds',
      'If an order is missing items or does not arrive, contact support '
          'within 24 hours and we will review a refund.',
    ),
    (
      'Changes',
      'We may update these terms. We will tell you in the app before '
          'important changes take effect.',
    ),
  ]);

  const LegalDocument(this.title, this.sections);

  final String title;
  final List<(String, String)> sections;
}
