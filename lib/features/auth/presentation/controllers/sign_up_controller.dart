/*
 * sign_up_controller.dart - request state behind the Sign Up screen.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';
import 'package:food_delivery_app/features/auth/domain/auth_repository.dart';

/*
 * signUpControllerProvider - one instance per open Sign Up screen.
 **/
final signUpControllerProvider =
    AsyncNotifierProvider.autoDispose<SignUpController, void>(
  SignUpController.new,
);

/*
 * SignUpController - creates the account.
 **/
class SignUpController extends AsyncActionNotifier {
  /*
   * signUp - the outcome on success, null on failure (the error is in
   * state for the screen's snack bar).
   **/
  Future<SignUpOutcome?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    SignUpOutcome? outcome;
    final ok = await run(() async {
      outcome = await ref
          .read(authRepositoryProvider)
          .signUp(name: name, email: email, password: password);
    });
    return ok ? outcome : null;
  }
}
