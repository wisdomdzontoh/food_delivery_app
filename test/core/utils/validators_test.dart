/*
 * validators_test.dart - unit tests for Validators (pure functions,
 * so plain test() is enough: no widgets involved).
 **/
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/core/utils/validators.dart';

/*
 * main - group() bundles related tests under one name in the output.
 **/
void main() {
  group('Validators.email', () {
    test('rejects empty input', () {
      expect(Validators.email(''), 'Please enter your email');
      expect(Validators.email(null), 'Please enter your email');
    });

    test('rejects malformed addresses', () {
      for (final input in ['user', 'user@', 'user@site', 'a b@c.com']) {
        expect(Validators.email(input), isNotNull, reason: input);
      }
    });

    test('accepts valid addresses, ignoring outer spaces', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('  first.last@mail.co.uk '), isNull);
    });
  });

  group('Validators.password', () {
    test('rejects empty and short passwords', () {
      expect(Validators.password(''), 'Please enter your password');
      expect(Validators.password('1234567'), isNotNull);
    });

    test('accepts passwords at the minimum length', () {
      expect(Validators.password('12345678'), isNull);
    });
  });
}
