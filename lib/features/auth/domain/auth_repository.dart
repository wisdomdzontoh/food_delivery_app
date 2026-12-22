/*
 * auth_repository.dart - contract for account and password operations.
 * Screens depend on this interface; the backend (REST, Firebase, ...)
 * is an implementation detail chosen in the data layer.
 **/

/*
 * SignUpOutcome - signedIn: continue into the app; confirmEmail: the
 * account exists but its email must be confirmed (link sent).
 **/
enum SignUpOutcome { signedIn, confirmEmail }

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
   * passwordRecoveries - fires when a reset link from the email opened
   * the app (a short recovery session is now active).
   **/
  Stream<void> get passwordRecoveries;

  /*
   * emailConfirmations - fires when the sign-up confirmation link
   * opened the app and signed the new user in.
   **/
  Stream<void> get emailConfirmations;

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
   * signUp - create an account; signs in straight away unless the
   * project requires email confirmation.
   **/
  Future<SignUpOutcome> signUp({
    required String name,
    required String email,
    required String password,
  });

  /*
   * sendPasswordResetCode - email a reset link (or a 6-digit code when
 * SupabaseConfig.passwordResetWithCode) to [email].
   **/
  Future<void> sendPasswordResetCode({required String email});

  /*
   * verifyResetCode - check the code before asking for a new password
 * (with Supabase this also starts a short recovery session).
   **/
  Future<void> verifyResetCode({required String email, required String code});

  /*
   * resetPassword - set [newPassword] for the recovery session started
 * by the link or by verifyResetCode ([code] may be empty).
   **/
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}
