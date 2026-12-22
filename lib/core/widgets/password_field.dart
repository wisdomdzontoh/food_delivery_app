/*
 * password_field.dart - AppTextField with a show/hide eye toggle.
 * Reused by Log In, Sign Up and password reset.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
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
    this.enabled = true,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;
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
   * build - Figma's eye icon while hidden; a crossed-out eye once shown
   * (the design has no asset for that state).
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
      autofillHints: const [AutofillHints.password],
      onFieldSubmitted: widget.onFieldSubmitted,
      suffix: IconButton(
        tooltip: _obscured ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _obscured = !_obscured),
        icon: _obscured
            ? SvgPicture.asset(AppAssets.iconEye)
            : const Icon(
                Icons.visibility_off_outlined,
                color: AppColors.iconMuted,
              ),
      ),
    );
  }
}
