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
   * currentUserId - signed-in user's id, or null.
   **/
  String? get currentUserId;

  /*
   * userIdChanges - emits on sign in / sign out / token refresh.
   **/
  Stream<String?> get userIdChanges;

  /*
   * restoreSession - called at launch: true if a remembered session
   * exists; a session the user chose not to remember is ended.
   **/
  Future<bool> restoreSession();

  Future<void> signOut();

  /*
   * deleteAccount - permanently removes the account and its data.
   **/
  Future<void> deleteAccount();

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
   * signUp - create an account and sign the new user in. Throws
 * AuthException if the email must be confirmed first.
   **/
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });

  /*
   * sendPasswordResetCode - email a 6-digit one-time code to [email].
   **/
  Future<void> sendPasswordResetCode({required String email});

  /*
   * verifyResetCode - check the code before asking for a new password
 * (with Supabase this also starts a short recovery session).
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
