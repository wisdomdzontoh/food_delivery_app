/*
 * forgot_password_screen.dart - step 1 of password reset: ask for the
 * account email and send a code (Figma "Forgot Password").
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_text_field.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/auth/presentation/controllers/password_reset_controllers.dart';
import 'package:food_delivery_app/features/auth/presentation/widgets/auth_scaffold.dart';

/*
 * ForgotPasswordScreen - one email field and SEND CODE.
 **/
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

/*
 * _ForgotPasswordScreenState - owns the form key and email controller.
 **/
class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  /*
   * dispose - release the controller.
   **/
  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /*
   * _submit - send the code, then open Verification with the email
   * passed as the route argument.
   **/
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final success =
        await ref.read(sendResetCodeControllerProvider.notifier).send(email);
    if (!success || !mounted) return;
    Navigator.of(context).pushNamed(AppRoutes.verification, arguments: email);
  }

  /*
   * build - the subtitle replaces Figma's copy-pasted log-in text.
   **/
  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(sendResetCodeControllerProvider, context);
    final isLoading = ref.watch(sendResetCodeControllerProvider).isLoading;

    return AuthScaffold(
      title: 'Forgot Password',
      subtitle: "Enter your email and we'll send you a code",
      showBackButton: true,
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
              textInputAction: TextInputAction.send,
              autofillHints: const [AutofillHints.email],
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSizes.xl),
            PrimaryButton(
              label: 'Send code',
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
