/*
 * demo_auth_repository.dart - TEMPORARY AuthRepository with no backend.
 * Simulates network latency so loading and error states are real.
 * Replace with the real backend implementation; only the provider
 * below changes, no screen does.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';
import 'package:food_delivery_app/features/auth/domain/auth_repository.dart';

/*
 * authRepositoryProvider - the app-wide AuthRepository.
 **/
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const DemoAuthRepository(),
);

/*
 * DemoAuthRepository - accepts any valid credentials, except the
 * password [rejectedPassword], which simulates a failed login.
 **/
class DemoAuthRepository implements AuthRepository {
  const DemoAuthRepository();

  static const String rejectedPassword = 'wrongpassword';

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    await Future<void>.delayed(AppDurations.demoNetworkDelay);
    if (password == rejectedPassword) {
      throw const AuthException('Incorrect email or password');
    }
  }
}
