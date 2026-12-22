/*
 * auth_repository.dart - contract for signing users in and out.
 * Screens depend on this interface; the backend (REST, Firebase, ...)
 * is an implementation detail chosen in the data layer.
 **/

/*
 * AuthRepository - implementations throw AuthException on failure.
 **/
abstract interface class AuthRepository {
  /*
   * signInWithEmail - authenticate with email and password.
   * [rememberMe] asks the implementation to persist the session.
   **/
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  });
}
