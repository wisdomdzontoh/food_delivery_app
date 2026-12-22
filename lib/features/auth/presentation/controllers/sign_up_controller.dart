/*
 * sign_up_controller.dart - request state behind the Sign Up screen.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';

/*
 * signUpControllerProvider - one instance per open Sign Up screen.
 **/
final signUpControllerProvider =
    AsyncNotifierProvider.autoDispose<SignUpController, void>(
  SignUpController.new,
);

/*
 * SignUpController - creates the account; returns true on success.
 **/
class SignUpController extends AsyncActionNotifier {
  /*
   * signUp - delegates to the repository through run().
   **/
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return run(
      () => ref.read(authRepositoryProvider).signUp(
            name: name,
            email: email,
            password: password,
          ),
    );
  }
}
