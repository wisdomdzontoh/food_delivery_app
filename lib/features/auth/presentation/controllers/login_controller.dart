/*
 * login_controller.dart - state and logic behind the Log In screen.
 * AsyncNotifier holds an AsyncValue: AsyncData (idle/success),
 * AsyncLoading (request in flight) or AsyncError (failed). The screen
 * just renders whichever one it is.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/auth/data/demo_auth_repository.dart';

/*
 * loginControllerProvider - autoDispose: state is thrown away when the
 * Log In screen closes, so a stale error never reappears.
 **/
final loginControllerProvider =
    AsyncNotifierProvider.autoDispose<LoginController, void>(
  LoginController.new,
);

/*
 * LoginController - no data to load up front, so build() returns void
 * (the initial state is AsyncData(null) = idle).
 **/
class LoginController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /*
   * signIn - runs the request; AsyncValue.guard turns a thrown error into
   * AsyncError instead of crashing. Returns true on success.
   **/
  Future<bool> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signInWithEmail(
            email: email,
            password: password,
            rememberMe: rememberMe,
          ),
    );
    // The screen may have closed while we waited.
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }
}
