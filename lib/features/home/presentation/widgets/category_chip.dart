/*
 * category_chip.dart - Home's category pill: round photo + name.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';

/*
 * CategoryChip - selected = warm yellow fill (Figma), else white with
 * a soft shadow.
 **/
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final FoodCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.radiusPill);
    return Semantics(
      button: true,
      selected: selected,
      label: category.name,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        height: AppSizes.categoryPillHeight,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.white,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: selected ? AppColors.pillShadow : AppColors.cardShadow,
              blurRadius: AppSizes.xl,
              offset: const Offset(AppSizes.md - AppSizes.xs, AppSizes.md - AppSizes.xs),
            ),
          ],
        ),
        child: Material(
          color: AppColors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.sm,
                AppSizes.sm,
                AppSizes.lg,
                AppSizes.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppNetworkImage(
                    url: category.imageUrl,
                    width: AppSizes.categoryPillIcon,
                    height: AppSizes.categoryPillIcon,
                    borderRadius: radius,
                  ),
                  const SizedBox(width: AppSizes.md - AppSizes.xs),
                  Text(
                    category.name,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.textHeading,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
