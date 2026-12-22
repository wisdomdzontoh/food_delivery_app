/*
 * password_reset_controllers.dart - request state for the three steps
 * of resetting a password: send code, verify code, set new password.
 * Separate providers, because each step is its own screen and the
 * screens are stacked (an error on one must not show on another).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';

/*
 * sendResetCodeControllerProvider - Forgot Password screen.
 **/
final sendResetCodeControllerProvider =
    AsyncNotifierProvider.autoDispose<SendResetCodeController, void>(
  SendResetCodeController.new,
);

/*
 * verifyCodeControllerProvider - Verification screen (verify button).
 **/
final verifyCodeControllerProvider =
    AsyncNotifierProvider.autoDispose<VerifyCodeController, void>(
  VerifyCodeController.new,
);

/*
 * resendCodeControllerProvider - Verification screen (resend link);
 * separate so resending doesn't spin the VERIFY button.
 **/
final resendCodeControllerProvider =
    AsyncNotifierProvider.autoDispose<SendResetCodeController, void>(
  SendResetCodeController.new,
);

/*
 * resetPasswordControllerProvider - Reset Password screen.
 **/
final resetPasswordControllerProvider =
    AsyncNotifierProvider.autoDispose<ResetPasswordController, void>(
  ResetPasswordController.new,
);

/*
 * SendResetCodeController - emails a one-time code.
 **/
class SendResetCodeController extends AsyncActionNotifier {
  /*
   * send - returns true once the code is on its way.
   **/
  Future<bool> send(String email) => run(
        () => ref
            .read(authRepositoryProvider)
            .sendPasswordResetCode(email: email),
      );
}

/*
 * VerifyCodeController - checks the code the user typed.
 **/
class VerifyCodeController extends AsyncActionNotifier {
  /*
   * verify - returns true if the code is valid.
   **/
  Future<bool> verify({required String email, required String code}) => run(
        () => ref
            .read(authRepositoryProvider)
            .verifyResetCode(email: email, code: code),
      );
}

/*
 * ResetPasswordController - saves the new password.
 **/
class ResetPasswordController extends AsyncActionNotifier {
  /*
   * reset - returns true once the password is changed.
   **/
  Future<bool> reset({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      run(
        () => ref.read(authRepositoryProvider).resetPassword(
              email: email,
              code: code,
              newPassword: newPassword,
            ),
      );
}
