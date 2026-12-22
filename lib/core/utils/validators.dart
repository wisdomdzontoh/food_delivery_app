/*
 * validators.dart - reusable form field validators.
 * Flutter's FormField validator contract: return null when valid,
 * or the error message to show under the field.
 **/

/*
 * Validators - pure static functions, easy to unit test.
 **/
abstract final class Validators {
  static const int minNameLength = 2;
  static const int minPasswordLength = 8;

  // Pragmatic check (something@domain.tld); the server is the real judge.
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _digits = RegExp(r'^\d+$');

  /*
   * name - required, at least [minNameLength] visible characters.
   **/
  static String? name(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Please enter your name';
    if (input.length < minNameLength) return 'Please enter your full name';
    return null;
  }

  /*
   * email - required, and must look like an email address.
   **/
  static String? email(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Please enter your email';
    if (!_email.hasMatch(input)) return 'Please enter a valid email';
    return null;
  }

  /*
   * password - required, with a minimum length.
   **/
  static String? password(String? value) {
    final input = value ?? '';
    if (input.isEmpty) return 'Please enter your password';
    if (input.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }

  /*
   * confirmPassword - builds a validator that compares against the
   * current value of the first password field (a closure: the returned
   * function "remembers" [original]).
   **/
  static String? Function(String?) confirmPassword(
    String Function() original,
  ) {
    return (value) {
      if ((value ?? '').isEmpty) return 'Please re-type your password';
      if (value != original()) return 'Passwords do not match';
      return null;
    };
  }

  /*
   * otp - exactly [length] digits.
   **/
  static String? otp(String? value, {required int length}) {
    final input = value ?? '';
    if (input.length != length || !_digits.hasMatch(input)) {
      return 'Please enter the $length-digit code';
    }
    return null;
  }

  /*
   * notBlank - any non-blank text; [field] names it in the message.
   **/
  static String? Function(String?) notBlank(String field) {
    return (value) =>
        (value ?? '').trim().isEmpty ? 'Please enter $field' : null;
  }

  /*
   * phone - 7 to 15 digits; spaces, dashes, brackets and + allowed.
   **/
  static String? phone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[\s\-()+]'), '');
    if (digits.isEmpty) return 'Please enter your phone number';
    if (!_digits.hasMatch(digits) || digits.length < 7 || digits.length > 15) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  /*
   * cardNumber - 13-19 digits passing the Luhn checksum (catches most
   * typos before the payment provider is called).
   **/
  static String? cardNumber(String? value) {
    final digits = (value ?? '').replaceAll(' ', '');
    if (digits.isEmpty) return 'Please enter the card number';
    if (!_digits.hasMatch(digits) || digits.length < 13 || digits.length > 19) {
      return 'Please enter a valid card number';
    }
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      var d = int.parse(digits[digits.length - 1 - i]);
      if (i.isOdd) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
    }
    return sum % 10 == 0 ? null : 'This card number is not valid';
  }

  /*
   * expiry - "MM/YYYY" not in the past. [now] is injectable for tests.
   **/
  static String? expiry(String? value, {DateTime? now}) {
    final match = RegExp(r'^(\d{2})/(\d{4})$').firstMatch(value ?? '');
    if (match == null) return 'Use MM/YYYY';
    final month = int.parse(match.group(1)!);
    final year = int.parse(match.group(2)!);
    if (month < 1 || month > 12) return 'Invalid month';
    final today = now ?? DateTime.now();
    if (year < today.year || (year == today.year && month < today.month)) {
      return 'This card has expired';
    }
    return null;
  }

  /*
   * cvc - the 3 (or 4 for Amex) digits on the back.
   **/
  static String? cvc(String? value) {
    final input = value ?? '';
    if (!_digits.hasMatch(input) || input.length < 3 || input.length > 4) {
      return 'Invalid CVC';
    }
    return null;
  }
}
