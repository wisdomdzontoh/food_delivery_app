/*
 * otp_code_field.dart - one-time code input drawn as separate boxes.
 * One real (invisible) TextField takes the input; the boxes only show
 * it. That keeps paste, SMS/email autofill and backspace working,
 * which N separate fields handle badly.
 **/
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * OtpCodeField - digits only, [length] boxes. The parent owns the
 * [controller]; [onCompleted] fires when the last digit is typed.
 **/
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    this.length = 4,
    this.enabled = true,
    this.autofocus = true,
    this.onCompleted,
  });

  final TextEditingController controller;
  final int length;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

/*
 * _OtpCodeFieldState - owns the focus node and repaints on changes.
 **/
class _OtpCodeFieldState extends State<OtpCodeField> {
  final FocusNode _focusNode = FocusNode();

  /*
   * initState - listeners call setState so the boxes mirror the text
   * and the focused box highlight.
   **/
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    _focusNode.addListener(_refresh);
  }

  /*
   * dispose - remove listeners from the parent's controller (we don't
   * own it) and dispose the focus node (we do).
   **/
  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focusNode.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  /*
   * _onChanged - notify the parent once the code is complete.
   **/
  void _onChanged(String value) {
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  /*
   * build - the boxes underneath; the transparent TextField stretched on
   * top receives taps, keyboard input and autofill.
   **/
  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final activeIndex = _focusNode.hasFocus ? text.length : -1;

    return Semantics(
      label: 'Verification code, ${widget.length} digits',
      child: Stack(
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Boxes shrink (never past otpBox) so 6 digits fit
                // narrow phones.
                for (var i = 0; i < widget.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSizes.sm),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSizes.otpBox,
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _OtpBox(
                          digit: i < text.length ? text[i] : '',
                          isActive: i == activeIndex,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: widget.length,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _onChanged,
                decoration: const InputDecoration(
                  counterText: '',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/*
 * _OtpBox - one square box (size from the parent); orange outline
 * marks the next digit.
 **/
class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.digit, required this.isActive});

  final String digit;
  final bool isActive;

  /*
   * build - AnimatedContainer fades the outline in and out.
   **/
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.fast,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.inputFill,
          width: AppSizes.otpBoxBorder,
        ),
      ),
      child: Text(digit, style: AppTextStyles.otpDigit),
    );
  }
}
