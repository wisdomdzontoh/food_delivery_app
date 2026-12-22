/*
 * faq_test.dart - help-centre search matching.
 **/
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/features/support/domain/faq.dart';

const _faq = Faq(
  topic: FaqTopic.orders,
  question: 'Can I cancel my order?',
  answer: 'Yes, until the courier picks it up.',
);

/*
 * main - query is trimmed and case-insensitive.
 **/
void main() {
  test('blank query matches everything', () {
    expect(_faq.matches('  '), isTrue);
  });

  test('matches question or answer, ignoring case', () {
    expect(_faq.matches('CANCEL'), isTrue);
    expect(_faq.matches('courier'), isTrue);
  });

  test('unrelated words do not match', () {
    expect(_faq.matches('refund'), isFalse);
  });
}
