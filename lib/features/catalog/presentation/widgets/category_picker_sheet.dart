/*
 * category_picker_sheet.dart - bottom sheet listing every category,
 * opened from the "BURGER v" pill on the Category screen.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/catalog/domain/category.dart';

/*
 * CategoryPickerSheet - [show] resolves to the chosen id or null.
 **/
abstract final class CategoryPickerSheet {
  static Future<String?> show(
    BuildContext context, {
    required List<FoodCategory> categories,
    required String selectedId,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusSheet),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: AppSizes.md),
          children: [
            for (final c in categories)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPadding,
                ),
                leading: AppNetworkImage(
                  url: c.imageUrl,
                  width: AppSizes.avatarSm,
                  height: AppSizes.avatarSm,
                  borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                ),
                title: Text(c.name, style: AppTextStyles.body),
                trailing: c.id == selectedId
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                selected: c.id == selectedId,
                onTap: () => Navigator.of(sheetContext).pop(c.id),
              ),
          ],
        ),
      ),
    );
  }
}
