/*
 * search_entry_field.dart - Home's search box. It only looks like a
 * field: tapping opens the Search screen, which owns real typing.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * SearchEntryField - Semantics marks it as a button for screen
 * readers, since it is not editable here.
 **/
class SearchEntryField extends StatelessWidget {
  const SearchEntryField({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Search dishes, restaurants',
      excludeSemantics: true,
      child: Material(
        color: AppColors.searchFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
          child: SizedBox(
            height: AppSizes.inputHeight,
            child: Row(
              children: [
                const SizedBox(width: AppSizes.md + AppSizes.xs),
                SvgPicture.asset(AppAssets.iconSearch),
                const SizedBox(width: AppSizes.md),
                Text(
                  'Search dishes, restaurants',
                  style: AppTextStyles.hint.copyWith(
                    color: AppColors.textBody,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
