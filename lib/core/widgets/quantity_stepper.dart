/*
 * quantity_stepper.dart - "-  2  +" control (food details, cart).
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * QuantityStepper - stateless: the parent owns the number and gets
 * [onChanged]. [dark] = the navy pill used on food details; otherwise
 * small translucent circles for the dark cart screen.
 **/
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.dark = true,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool dark;

  /*
   * build - buttons disable at the limits instead of silently ignoring
   * taps; liveRegion makes screen readers announce the new value.
   **/
  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove,
          tooltip: 'Decrease quantity',
          small: !dark,
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: AppSizes.xl,
          child: Semantics(
            liveRegion: true,
            label: 'Quantity $value',
            excludeSemantics: true,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTextStyles.price.copyWith(color: AppColors.white),
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add,
          tooltip: 'Increase quantity',
          small: !dark,
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );

    if (!dark) return row;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
        child: row,
      ),
    );
  }
}

/*
 * _StepButton - round +/- button.
 **/
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.small,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool small;

  /*
   * build - translucent white fill reads on both dark backgrounds.
   **/
  @override
  Widget build(BuildContext context) {
    final size = small ? AppSizes.lg - AppSizes.xs / 2 : AppSizes.lg;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: size * 0.6),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.white.withValues(alpha: 0.2),
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.white.withValues(alpha: 0.08),
        disabledForegroundColor: AppColors.white.withValues(alpha: 0.4),
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
