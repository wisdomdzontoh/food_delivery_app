/*
 * sign_up_screen.dart - create an account (Figma "Sign Up").
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_text_field.dart';
import 'package:food_delivery_app/core/widgets/password_field.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/auth/domain/auth_repository.dart';
import 'package:food_delivery_app/features/auth/presentation/controllers/sign_up_controller.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/auth_scaffold.dart';

/*
 * SignUpScreen - name, email, password and confirmation.
 **/
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

/*
 * _SignUpScreenState - owns the form key and the four text controllers.
 **/
class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  /*
   * dispose - release every controller.
   **/
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /*
   * _submit - validate, create the account. Signed in: continue to
   * Location Access. Confirmation needed: say so clearly, then back to
   * Log In (the email link reopens the app signed in).
   **/
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final outcome = await ref.read(signUpControllerProvider.notifier).signUp(
          name: _nameController.text.trim(),
          email: email,
          password: _passwordController.text,
        );
    if (outcome == null || !mounted) return;
    if (outcome == SignUpOutcome.confirmEmail) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Confirm your email'),
          content: Text(
            'We sent a link to $email. Open it on this phone to finish '
            'signing up.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.locationAccess,
      (_) => false,
    );
  }

  /*
   * build - fields 24 px apart, button 48 px below (Figma spacing).
   **/
  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(signUpControllerProvider, context);
    final isLoading = ref.watch(signUpControllerProvider).isLoading;

    return AuthScaffold(
      title: 'Sign Up',
      subtitle: 'Please sign up to get started',
      showBackButton: true,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Name',
                hintText: 'John Doe',
                controller: _nameController,
                validator: Validators.name,
                enabled: !isLoading,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: AppSizes.lg),
              AppTextField(
                label: 'Email',
                hintText: 'example@gmail.com',
                controller: _emailController,
                validator: Validators.email,
                enabled: !isLoading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: AppSizes.lg),
              PasswordField(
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
                label: 'Sign up',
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
