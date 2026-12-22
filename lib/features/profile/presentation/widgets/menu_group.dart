/*
 * menu_group.dart - grey rounded card holding settings rows.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * MenuGroup - stacks [children] inside an inputFill card.
 **/
class MenuGroup extends StatelessWidget {
  const MenuGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md + 4,
        vertical: AppSizes.sm + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg + 1),
      ),
      child: Column(children: children),
    );
  }
}

/*
 * MenuTile - coloured icon in a white circle, label, chevron.
 * With [value] it becomes a read-only info row (Personal Info).
 * [trailing] replaces the chevron (a Switch, a badge...).
 **/
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    this.value,
    this.onTap,
    this.showChevron = true,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool showChevron;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
        child: Row(
          children: [
            CircleAvatar(
              radius: AppSizes.listIcon / 2,
              backgroundColor: AppColors.white,
              child: Icon(icon, color: iconColor, size: AppSizes.lg - 4),
            ),
            const SizedBox(width: AppSizes.md - 2),
            Expanded(
              child: value == null
                  ? Text(label, style: AppTextStyles.body.copyWith(
                      color: AppColors.textHeading,
                    ))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: AppTextStyles.label.copyWith(
                          color: AppColors.textHeading,
                        )),
                        const SizedBox(height: 2),
                        Text(
                          value!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
            ),
            if (trailing != null)
              trailing!
            else if (showChevron && onTap != null)
              const Icon(Icons.chevron_right, color: AppColors.textHeading),
          ],
        ),
      ),
    );
  }
}
