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
 * FakeAuthRepository - succeeds instantly, or throws [error] if set.
 * Records the last email it was called with.
 **/
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.error});

  final AuthException? error;
  String? lastEmail;

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    lastEmail = email;
    if (error != null) throw error!;
  }
}
