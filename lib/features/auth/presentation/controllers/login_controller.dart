/*
 * login_controller.dart - request state behind the Log In screen.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';

/*
 * loginControllerProvider - autoDispose: state is thrown away when the
 * screen closes, so a stale error never reappears.
 **/
final loginControllerProvider =
    AsyncNotifierProvider.autoDispose<LoginController, void>(
  LoginController.new,
);

/*
 * LoginController - loading/error handling comes from AsyncActionNotifier.
 **/
class LoginController extends AsyncActionNotifier {
  /*
   * signIn - returns true on success.
   **/
  Future<bool> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    return run(
      () => ref.read(authRepositoryProvider).signInWithEmail(
            email: email,
            password: password,
            rememberMe: rememberMe,
          ),
    );
  }
}
