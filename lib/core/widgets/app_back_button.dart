/*
 * app_back_button.dart - the round white back button from Figma.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';

/*
 * AppBackButton - pops the current route by default.
 * maybePop respects PopScope, so screens can still block leaving.
 **/
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  /*
   * build - IconButton gives the 48 px tap target, tooltip and
   * screen-reader label; the SVG is the 45 px circle itself.
   **/
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      padding: EdgeInsets.zero,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      icon: SvgPicture.asset(
        AppAssets.iconBack,
        width: AppSizes.iconButton,
        height: AppSizes.iconButton,
      ),
    );
  }
}
