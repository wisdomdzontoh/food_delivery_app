/*
 * login_screen.dart - email/password sign in (Figma Log In_Empty/_type).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/app_text_field.dart';
import 'package:food_delivery_app/core/widgets/link_button.dart';
import 'package:food_delivery_app/core/widgets/password_field.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/auth/presentation/controllers/login_controller.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/remember_me_checkbox.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/social_login_buttons.dart';

/*
 * LoginScreen - UI-only state (text, checkbox) lives here; request
 * state (loading/error) lives in LoginController.
 **/
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

/*
 * _LoginScreenState - owns the form key and text controllers.
 **/
class _LoginScreenState extends ConsumerState<LoginScreen> {
  // GlobalKey gives access to the Form's state to validate all fields.
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  /*
   * dispose - text controllers hold listeners; always dispose them.
   **/
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /*
   * _submit - validate, hide keyboard, sign in, then move on.
   **/
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final success = await ref.read(loginControllerProvider.notifier).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          rememberMe: _rememberMe,
        );
    if (!success || !mounted) return;
    // Signed in: drop every auth screen so Back can't return to them.
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.locationAccess,
      (_) => false,
    );
  }

  /*
   * _onSocialPressed - providers need a backend; say so honestly.
   **/
  void _onSocialPressed(SocialProvider provider) {
    AppSnackBar.show(
      context,
      '${provider.label} sign-in is not available yet',
    );
  }

  /*
   * build - ref.watch rebuilds on every state change (for the spinner);
   * listenForErrors shows a snack bar once per failure.
   **/
  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(loginControllerProvider, context);
    final isLoading = ref.watch(loginControllerProvider).isLoading;

    return AuthScaffold(
      title: 'Log In',
      subtitle: 'Please sign in to your existing account',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSizes.sm),
              // Wrap (not Row): with large system fonts the two items
              // move onto separate lines instead of overflowing.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Nudge left so the box, not its tap area, aligns.
                  Transform.translate(
                    offset: const Offset(-AppSizes.md + AppSizes.xs, 0),
                    child: RememberMeCheckbox(
                      value: _rememberMe,
                      onChanged: (value) =>
                          setState(() => _rememberMe = value),
                    ),
                  ),
                  LinkButton(
                    label: 'Forgot Password',
                    onPressed: isLoading
                        ? null
                        : () => Navigator.of(context)
                            .pushNamed(AppRoutes.forgotPassword),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),
              PrimaryButton(
                label: 'Log in',
                isLoading: isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSizes.xl),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    "Don't have an account?",
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  LinkButton(
                    label: 'SIGN UP',
                    style: AppTextStyles.button,
                    onPressed: isLoading
                        ? null
                        : () => Navigator.of(context)
                            .pushNamed(AppRoutes.signUp),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              SocialLoginButtons(onPressed: _onSocialPressed),
            ],
          ),
        ),
      ),
    );
  }
}
