/*
 * auth_repository.dart - contract for account and password operations.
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

  /*
   * signUp - create an account and sign the new user in.
   **/
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });

  /*
   * sendPasswordResetCode - email a one-time code to [email].
   **/
  Future<void> sendPasswordResetCode({required String email});

  /*
   * verifyResetCode - check the code before asking for a new password.
   **/
  Future<void> verifyResetCode({required String email, required String code});

  /*
   * resetPassword - set [newPassword] using a verified [code].
   **/
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}
