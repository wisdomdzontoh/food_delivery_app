/*
 * reset_password_screen.dart - step 3 of password reset: choose a new
 * password. Not in Figma; built from the same auth components.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/password_field.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/auth/presentation/controllers/password_reset_controllers.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/auth_scaffold.dart';

/*
 * ResetPasswordArgs - route arguments: whose password, and the code
 * that proved it (empty when the user came from the email link).
 **/
class ResetPasswordArgs {
  const ResetPasswordArgs({required this.email, this.code = ''});

  final String email;
  final String code;
}

/*
 * ResetPasswordScreen - new password plus confirmation.
 **/
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.args});

  final ResetPasswordArgs args;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

/*
 * _ResetPasswordScreenState - owns the form key and two controllers.
 **/
class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  /*
   * dispose - release the controllers.
   **/
  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /*
   * _submit - save the password, then return to Log In, removing the
   * reset screens beneath. The messenger is read before navigating
   * because this screen's context is gone afterwards.
   **/
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final success =
        await ref.read(resetPasswordControllerProvider.notifier).reset(
              email: widget.args.email,
              code: widget.args.code,
              newPassword: _passwordController.text,
            );
    if (!success || !mounted) return;

    // Fresh Log In with nothing under it: the email link may have
    // opened this screen on top of any other screen.
    final navigator = Navigator.of(context);
    AppSnackBar.show(context, 'Password updated. Please log in.');
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  /*
   * build - same layout as the other auth forms.
   **/
  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(resetPasswordControllerProvider, context);
    final isLoading = ref.watch(resetPasswordControllerProvider).isLoading;

    return AuthScaffold(
      title: 'Reset Password',
      subtitle: 'Choose a new password for your account',
      showBackButton: true,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PasswordField(
                label: 'New password',
                controller: _passwordController,
                enabled: !isLoading,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: AppSizes.lg),
              PasswordField(
                label: 'Re-type password',
                controller: _confirmController,
                enabled: !isLoading,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.confirmPassword(
                  () => _passwordController.text,
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSizes.xxl),
              PrimaryButton(
                label: 'Save password',
                isLoading: isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
