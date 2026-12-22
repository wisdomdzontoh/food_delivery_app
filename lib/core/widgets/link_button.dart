/*
 * link_button.dart - inline orange text action ("Forgot Password",
 * "SIGN UP"). Looks like a link but keeps a 48 px tall tap target.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * LinkButton - TextButton with no side padding, in [style] (regular link
 * by default; pass AppTextStyles.button for the bold variant).
 **/
class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppTextStyles.link,
  });

  final String label;
  final VoidCallback? onPressed;
  final TextStyle style;

  /*
   * build - foregroundColor wins over the style's colour, so links are
   * always brand orange.
   **/
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: style,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
        minimumSize: const Size(0, AppSizes.minTapTarget),
      ),
      child: Text(label),
    );
  }
}
