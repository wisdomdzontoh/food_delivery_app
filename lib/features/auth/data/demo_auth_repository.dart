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
 * DemoAuthRepository - accepts every valid request, except these
 * values, which let you try the error paths by hand:
 * password [rejectedPassword], email [takenEmail], code [rejectedCode].
 **/
class DemoAuthRepository implements AuthRepository {
  const DemoAuthRepository();

  static const String rejectedPassword = 'wrongpassword';
  static const String takenEmail = 'taken@example.com';
  static const String rejectedCode = '0000';

  /*
   * _network - stands in for a request's round trip.
   **/
  Future<void> _network() =>
      Future<void>.delayed(AppDurations.demoNetworkDelay);

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    await _network();
    if (password == rejectedPassword) {
      throw const AuthException('Incorrect email or password');
    }
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _network();
    if (email.toLowerCase() == takenEmail) {
      throw const AuthException('An account with this email already exists');
    }
  }

  @override
  Future<void> sendPasswordResetCode({required String email}) => _network();

  @override
  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) async {
    await _network();
    if (code == rejectedCode) {
      throw const AuthException('That code is incorrect or has expired');
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _network();
}
