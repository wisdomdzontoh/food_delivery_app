/*
 * verification_screen.dart - step 2 of password reset: enter the code
 * emailed to the user (Figma "Verification").
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/otp_code_field.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/auth/presentation/controllers/password_reset_controllers.dart';
import 'package:food_delivery_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/resend_code_button.dart';

/*
 * VerificationScreen - [email] arrives as the route argument.
 **/
class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<VerificationScreen> createState() =>
      _VerificationScreenState();
}

/*
 * _VerificationScreenState - owns the code controller.
 **/
class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  // Supabase emails 6-digit one-time codes.
  static const int _codeLength = 6;

  final _codeController = TextEditingController();

  /*
   * dispose - release the controller.
   **/
  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  /*
   * _verify - check the code; on success continue to Reset Password,
   * on failure clear the boxes so the user can retype.
   **/
  Future<void> _verify() async {
    final code = _codeController.text;
    if (Validators.otp(code, length: _codeLength) != null) return;

    final success = await ref
        .read(verifyCodeControllerProvider.notifier)
        .verify(email: widget.email, code: code);
    if (!mounted) return;
    if (!success) {
      _codeController.clear();
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.resetPassword,
      arguments: ResetPasswordArgs(email: widget.email, code: code),
    );
  }

  /*
   * _resend - send a fresh code; tells ResendCodeButton if it worked.
   **/
  Future<bool> _resend() async {
    final sent = await ref
        .read(resendCodeControllerProvider.notifier)
        .send(widget.email);
    if (sent && mounted) {
      AppSnackBar.show(context, 'A new code has been sent');
    }
    return sent;
  }

  /*
   * build - ValueListenableBuilder rebuilds only the button when the
   * code changes (a TextEditingController is a ValueListenable).
   **/
  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(verifyCodeControllerProvider, context);
    ref.listenForErrors(resendCodeControllerProvider, context);
    final isVerifying = ref.watch(verifyCodeControllerProvider).isLoading;

    return AuthScaffold(
      title: 'Verification',
      subtitle: 'We have sent a code to your email',
      subtitleEmphasis: widget.email,
      showBackButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('CODE', style: Theme.of(context).textTheme.labelMedium),
              const Spacer(),
              ResendCodeButton(onResend: _resend),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          OtpCodeField(
            controller: _codeController,
            length: _codeLength,
            enabled: !isVerifying,
            onCompleted: (_) => _verify(),
          ),
          const SizedBox(height: AppSizes.xl),
          ValueListenableBuilder(
            valueListenable: _codeController,
            builder: (context, value, _) => PrimaryButton(
              label: 'Verify',
              isLoading: isVerifying,
              onPressed: value.text.length == _codeLength ? _verify : null,
            ),
          ),
        ],
      ),
    );
  }
}
