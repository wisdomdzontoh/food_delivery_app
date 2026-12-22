/*
 * selectable_pill.dart - the rounded tag used for filters, restaurant
 * menu tabs, recent searches and address labels.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * SelectablePill - selected = solid orange with white text, otherwise
 * a light grey outline. [square] makes the 48 px circle variant used
 * by the filter's price and rating options.
 **/
class SelectablePill extends StatelessWidget {
  const SelectablePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.square = false,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool square;
  final String? semanticLabel;

  /*
   * build - AnimatedContainer fades colour changes; Semantics exposes
   * the selected state ("selected, button") to screen readers.
   **/
  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.white : AppColors.textHeading;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppSizes.md + AppSizes.xs, color: foreground),
          if (label.isNotEmpty) const SizedBox(width: AppSizes.xs),
        ],
        if (label.isNotEmpty)
          Text(label, style: AppTextStyles.meta.copyWith(color: foreground)),
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            height: AppSizes.sizeOption - 2,
            width: square ? AppSizes.sizeOption : null,
            padding: square
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: AppSizes.md + 2),
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: selected ? AppColors.primary : AppColors.white,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
