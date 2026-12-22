/*
 * validators.dart - reusable form field validators.
 * Flutter's FormField validator contract: return null when valid,
 * or the error message to show under the field.
 **/

/*
 * Validators - pure static functions, easy to unit test.
 **/
abstract final class Validators {
  static const int minPasswordLength = 8;

  // Pragmatic check (something@domain.tld); the server is the real judge.
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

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
}
