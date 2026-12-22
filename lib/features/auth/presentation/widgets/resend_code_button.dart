/*
 * resend_code_button.dart - "Resend in 50s" countdown that turns into a
 * tappable "Resend" link (Figma Verification, top-right of CODE).
 **/
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * ResendCodeButton - counts down from [cooldown]. [onResend] returns
 * true if a new code was sent, which restarts the countdown.
 **/
class ResendCodeButton extends StatefulWidget {
  const ResendCodeButton({
    super.key,
    required this.onResend,
    this.cooldown = AppDurations.resendCooldown,
  });

  final Future<bool> Function() onResend;
  final Duration cooldown;

  @override
  State<ResendCodeButton> createState() => _ResendCodeButtonState();
}

/*
 * _ResendCodeButtonState - owns the ticking timer.
 **/
class _ResendCodeButtonState extends State<ResendCodeButton> {
  Timer? _timer;
  late int _secondsLeft;
  bool _sending = false;

  /*
   * initState - a code was just sent, so start counting immediately.
   **/
  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  /*
   * dispose - stop ticking when the screen closes.
   **/
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /*
   * _startCountdown - Timer.periodic calls back every second until
   * cancelled; we cancel it ourselves at zero.
   **/
  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = widget.cooldown.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  /*
   * _resend - ask the parent to send again; restart on success.
   **/
  Future<void> _resend() async {
    setState(() => _sending = true);
    final sent = await widget.onResend();
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (sent) _startCountdown();
    });
  }

  /*
   * build - while counting: "Resend in 49s" (disabled). After: "Resend".
   **/
  @override
  Widget build(BuildContext context) {
    final canResend = _secondsLeft <= 0 && !_sending;
    final linkStyle = AppTextStyles.bodySmall.copyWith(
      color: AppColors.textHeading,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );

    return TextButton(
      onPressed: canResend ? _resend : null,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
        minimumSize: const Size(0, AppSizes.minTapTarget),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Resend', style: linkStyle),
            if (_secondsLeft > 0)
              TextSpan(
                text: ' in ${_secondsLeft}s',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textHeading,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
