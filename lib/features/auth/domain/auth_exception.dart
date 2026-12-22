/*
 * auth_exception.dart - the one error type auth code throws.
 * Repositories translate backend/network errors into this, so the UI
 * only ever handles a user-presentable message.
 **/

/*
 * AuthException - carries a message safe to show to the user.
 **/
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}
