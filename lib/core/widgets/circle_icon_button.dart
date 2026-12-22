/*
 * circle_icon_button.dart - the 45 px round icon buttons used in top
 * bars (search, filter, more, close, favourite).
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * CircleIconButton - [icon] centred in a filled circle. IconButton
 * supplies the 48 px tap area, ripple and [tooltip] (screen readers).
 **/
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background = AppColors.iconButtonFill,
    this.foreground = AppColors.textPrimary,
    this.size = AppSizes.iconButton,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final double size;

  /*
   * build - IconButton.styleFrom paints the circle so the ripple is
   * clipped to it.
   **/
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: size * 0.45),
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
