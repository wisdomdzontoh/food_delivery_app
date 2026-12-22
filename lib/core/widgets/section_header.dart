/*
 * section_header.dart - "All Categories      See All >" rows.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * SectionHeader - title on the left; "See All" only when [onSeeAll]
 * is given.
 **/
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  /*
   * build - TextButton keeps the 48 px tap height for "See All".
   **/
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.sectionTitle),
          ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textHeading,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('See All', style: AppTextStyles.meta),
                SizedBox(width: AppSizes.xs),
                Icon(
                  Icons.chevron_right,
                  size: AppSizes.md + AppSizes.xs,
                  color: AppColors.textHint,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
