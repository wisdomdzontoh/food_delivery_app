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
  group('Validators.name', () {
    test('rejects empty and one-letter names', () {
      expect(Validators.name('  '), 'Please enter your name');
      expect(Validators.name('J'), isNotNull);
    });

    test('accepts a normal name', () {
      expect(Validators.name('Jane Doe'), isNull);
    });
  });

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

  group('Validators.confirmPassword', () {
    final validate = Validators.confirmPassword(() => 'secret123');

    test('requires a value that matches', () {
      expect(validate(''), 'Please re-type your password');
      expect(validate('secret124'), 'Passwords do not match');
      expect(validate('secret123'), isNull);
    });
  });

  group('Validators.otp', () {
    test('needs exactly the right number of digits', () {
      expect(Validators.otp('123', length: 4), isNotNull);
      expect(Validators.otp('12a4', length: 4), isNotNull);
      expect(Validators.otp('1234', length: 4), isNull);
    });
  });

  group('Validators.cardNumber', () {
    test('accepts a Luhn-valid number with spaces', () {
      expect(Validators.cardNumber('4242 4242 4242 4242'), isNull);
    });

    test('rejects a typo and short input', () {
      expect(Validators.cardNumber('4242 4242 4242 4241'), isNotNull);
      expect(Validators.cardNumber('4242'), isNotNull);
    });
  });

  group('Validators.expiry', () {
    final now = DateTime(2026, 6, 15);

    test('accepts this month and later', () {
      expect(Validators.expiry('06/2026', now: now), isNull);
      expect(Validators.expiry('01/2030', now: now), isNull);
    });

    test('rejects past dates and bad formats', () {
      expect(Validators.expiry('05/2026', now: now), 'This card has expired');
      expect(Validators.expiry('13/2030', now: now), 'Invalid month');
      expect(Validators.expiry('6/26', now: now), 'Use MM/YYYY');
    });
  });

  group('Validators.phone and cvc', () {
    test('phone allows common separators', () {
      expect(Validators.phone('408-841-0926'), isNull);
      expect(Validators.phone('12'), isNotNull);
    });

    test('cvc needs 3 or 4 digits', () {
      expect(Validators.cvc('123'), isNull);
      expect(Validators.cvc('12'), isNotNull);
    });
  });
}
