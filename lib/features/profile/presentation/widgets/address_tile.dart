/*
 * address_tile.dart - one saved address on My Address.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';

/*
 * AddressTile - tap to deliver here; edit and delete on the right.
 **/
class AddressTile extends StatelessWidget {
  const AddressTile({
    super.key,
    required this.address,
    required this.selected,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Address address;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /*
   * _icon - one icon and accent per label.
   **/
  (IconData, Color) get _icon => switch (address.label) {
    AddressLabel.home => (Icons.home_outlined, AppColors.accentBlue),
    AddressLabel.work => (Icons.work_outline, AppColors.accentIndigo),
    AddressLabel.other => (Icons.place_outlined, AppColors.accentOrange),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _icon;
    return Semantics(
      selected: selected,
      child: Material(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg + 1),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg + 1),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.md - 1,
              AppSizes.md,
              AppSizes.xs,
              AppSizes.md,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg + 1),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: AppSizes.xl - AppSizes.sm,
                  backgroundColor: AppColors.white,
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: AppSizes.md - 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            address.label.title.toUpperCase(),
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textHeading,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (selected) ...[
                            const SizedBox(width: AppSizes.sm),
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                              size: AppSizes.md,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSizes.xs + 2),
                      Text(
                        address.line,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textHeading.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit ${address.label.title} address',
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                    size: AppSizes.md + 2,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete ${address.label.title} address',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.primary,
                    size: AppSizes.md + 2,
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
