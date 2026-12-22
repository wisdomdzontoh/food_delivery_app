/*
 * password_field.dart - AppTextField with a show/hide eye toggle.
 * Reused by Log In, Sign Up and password reset.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/utils/validators.dart';
import 'package:food_delivery_app/core/widgets/app_text_field.dart';

/*
 * PasswordField - stateful only for the local "obscured" flag; this is
 * UI-only state, so plain setState is the right tool (no Riverpod).
 **/
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.validator = Validators.password,
    this.textInputAction = TextInputAction.done,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;

  // Use AutofillHints.newPassword on sign-up/reset so the OS can
  // suggest a strong password.
  final Iterable<String> autofillHints;
  final bool enabled;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

/*
 * _PasswordFieldState - holds whether the text is hidden.
 **/
class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  /*
   * build - the icon shows what a tap will do: eye = show the text,
   * eye-off = hide it again (both icons from Figma).
   **/
  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      hintText: '••••••••••',
      validator: widget.validator,
      obscureText: _obscured,
      enabled: widget.enabled,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onFieldSubmitted: widget.onFieldSubmitted,
      suffix: IconButton(
        tooltip: _obscured ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _obscured = !_obscured),
        icon: SvgPicture.asset(
          _obscured ? AppAssets.iconEye : AppAssets.iconEyeOff,
        ),
      ),
    );
  }
}
