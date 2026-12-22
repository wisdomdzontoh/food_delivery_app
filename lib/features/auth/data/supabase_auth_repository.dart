/*
 * supabase_auth_repository.dart - AuthRepository on Supabase Auth.
 * Password reset: Supabase's default email link opens the app (see
 * SupabaseConfig.passwordResetRedirect); with custom SMTP the email
 * can carry a 6-digit code instead ({{ .Token }}).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import 'package:food_delivery_app/core/backend/supabase_config.dart';
import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/core/storage/shared_preferences_provider.dart';
import 'package:food_delivery_app/core/storage/storage_keys.dart';
import 'package:food_delivery_app/features/auth/domain/auth_exception.dart';
import 'package:food_delivery_app/features/auth/domain/auth_repository.dart';

/*
 * authRepositoryProvider - the app-wide AuthRepository.
 **/
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

/*
 * SupabaseAuthRepository - sessions are persisted by supabase_flutter;
 * "Remember me" decides whether we keep them at next launch.
 **/
class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._client, this._prefs);

  final SupabaseClient _client;
  final SharedPreferencesWithCache _prefs;

  GoTrueClient get _auth => _client.auth;

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  Stream<String?> get userIdChanges =>
      _auth.onAuthStateChange.map((state) => state.session?.user.id);

  @override
  Future<bool> restoreSession() async {
    if (_auth.currentSession == null) return false;
    if (_prefs.getBool(StorageKeys.rememberMe) ?? true) return true;
    await signOut();
    return false;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    return supabaseGuard(() async {
      // Cleared first: the signedIn event below must not be mistaken
      // for a confirmation link (see emailConfirmations).
      await _prefs.setBool(StorageKeys.awaitingEmailConfirmation, false);
      await _auth.signInWithPassword(email: email.trim(), password: password);
      await _prefs.setBool(StorageKeys.rememberMe, rememberMe);
    });
  }

  /*
   * signUp - full_name goes in user metadata; the database trigger
   * copies it into public.profiles.
   **/
  @override
  Future<SignUpOutcome> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return supabaseGuard(() async {
      final response = await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': name.trim()},
        emailRedirectTo: SupabaseConfig.authCallbackRedirect,
      );
      // "Confirm email" is on in the dashboard: no session yet.
      if (response.session == null) {
        await _prefs.setBool(StorageKeys.awaitingEmailConfirmation, true);
        return SignUpOutcome.confirmEmail;
      }
      await _prefs.setBool(StorageKeys.rememberMe, true);
      return SignUpOutcome.signedIn;
    });
  }

  @override
  Stream<void> get passwordRecoveries => _auth.onAuthStateChange
      .where((s) => s.event == AuthChangeEvent.passwordRecovery)
      .map((_) {});

  /*
   * emailConfirmations - a sign-in we didn't start from Log In, while a
   * sign-up is waiting for confirmation, came from the email link.
   **/
  @override
  Stream<void> get emailConfirmations => _auth.onAuthStateChange
      .where(
        (s) =>
            s.event == AuthChangeEvent.signedIn &&
            (_prefs.getBool(StorageKeys.awaitingEmailConfirmation) ?? false),
      )
      .asyncMap((_) async {
        await _prefs.setBool(StorageKeys.awaitingEmailConfirmation, false);
        await _prefs.setBool(StorageKeys.rememberMe, true);
      });

  /*
   * sendPasswordResetCode - PKCE link: it must be opened on this phone
   * (the app holds the matching secret).
   **/
  @override
  Future<void> sendPasswordResetCode({required String email}) => supabaseGuard(
    () => _auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: SupabaseConfig.passwordResetRedirect,
    ),
  );

  @override
  Future<void> verifyResetCode({required String email, required String code}) {
    return supabaseGuard(
      () => _auth.verifyOTP(
        email: email.trim(),
        token: code,
        type: OtpType.recovery,
      ),
    );
  }

  /*
   * resetPassword - uses the recovery session from verifyResetCode,
   * then signs out so the user logs in with the new password.
   **/
  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return supabaseGuard(() async {
      if (_auth.currentSession == null) {
        throw const AuthException(
          'Your reset link has expired. Please request a new one.',
        );
      }
      await _auth.updateUser(UserAttributes(password: newPassword));
      await _auth.signOut();
    });
  }

  @override
  Future<void> signOut() => supabaseGuard(() => _auth.signOut());

  @override
  Future<void> deleteAccount() {
    return supabaseGuard(() async {
      await _client.rpc<void>('delete_account');
      // The server session is gone; clear the local one too.
      await _auth.signOut(scope: SignOutScope.local);
    });
  }
}
