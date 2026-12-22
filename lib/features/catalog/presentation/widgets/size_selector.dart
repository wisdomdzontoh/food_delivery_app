/*
 * size_selector.dart - "SIZE:  10"  14"  16"" round options.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/catalog/domain/food_item.dart';

/*
 * SizeSelector - single choice; the parent owns [selected].
 **/
class SizeSelector extends StatelessWidget {
  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onSelected,
  });

  final List<FoodSize> sizes;
  final FoodSize? selected;
  final ValueChanged<FoodSize> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'SIZE:',
          style: AppTextStyles.label.copyWith(color: AppColors.textHeading),
        ),
        const SizedBox(width: AppSizes.md),
        for (final size in sizes) ...[
          _SizeOption(
            size: size,
            selected: size == selected,
            onTap: () => onSelected(size),
          ),
          const SizedBox(width: AppSizes.sm + 2),
        ],
      ],
    );
  }
}

/*
 * _SizeOption - 48 px circle; orange when chosen.
 **/
class _SizeOption extends StatelessWidget {
  const _SizeOption({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final FoodSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${size.inches} inch',
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          width: AppSizes.sizeOption,
          height: AppSizes.sizeOption,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? AppColors.primary : AppColors.inputFill,
          ),
          child: Text(
            size.label,
            style: AppTextStyles.price.copyWith(
              color: selected ? AppColors.white : AppColors.textPrimary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
