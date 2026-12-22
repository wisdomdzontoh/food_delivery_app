/*
 * fakes.dart - in-memory test doubles for repositories.
 * Injected with provider overrides, so tests never touch real storage
 * or wait on simulated network delays.
 **/
import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';
import 'package:food_delivery_app/features/auth/domain/auth_repository.dart';
import 'package:food_delivery_app/features/onboarding/domain/onboarding_repository.dart';

/*
 * FakeOnboardingRepository - remembers completion in a field.
 **/
class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({this.completed = false});

  bool completed;

  @override
  bool get isCompleted => completed;

  @override
  Future<void> markCompleted() async => completed = true;
}

/*
 * FakeAuthRepository - succeeds instantly unless the matching *Error
 * is set. [calls] records method names in order, for assertions.
 **/
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.signInError,
    this.signUpError,
    this.verifyError,
    this.userId,
    this.signUpOutcome = SignUpOutcome.signedIn,
  });

  final SignUpOutcome signUpOutcome;

  // Signed-in user's id; null = signed out.
  String? userId;

  final AuthException? signInError;
  final AuthException? signUpError;
  final AuthException? verifyError;

  final List<String> calls = [];
  String? lastEmail;

  /*
   * _record - remember a call, then fail if [error] is set.
   **/
  Future<void> _record(String call, String email, AuthException? error) {
    calls.add(call);
    lastEmail = email;
    return error == null ? Future.value() : Future.error(error);
  }

  @override
  String? get currentUserId => userId;

  @override
  Stream<String?> get userIdChanges => const Stream.empty();

  @override
  Stream<void> get passwordRecoveries => const Stream.empty();

  @override
  Stream<void> get emailConfirmations => const Stream.empty();

  @override
  Future<bool> restoreSession() async => userId != null;

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    userId = null;
  }

  @override
  Future<void> deleteAccount() async {
    calls.add('deleteAccount');
    userId = null;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  }) => _record('signIn', email, signInError);

  @override
  Future<SignUpOutcome> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _record('signUp', email, signUpError);
    return signUpOutcome;
  }

  @override
  Future<void> sendPasswordResetCode({required String email}) =>
      _record('sendCode', email, null);

  @override
  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) => _record('verify', email, verifyError);

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _record('reset', email, null);
}
