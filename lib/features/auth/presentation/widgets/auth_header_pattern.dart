/*
 * auth_header_pattern.dart - faint sunburst and dashed path drawn on the
 * dark header of every auth screen (Figma "BG Asset").
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';

/*
 * AuthHeaderPattern - rebuilds the header area of the 375 px Figma frame
 * and scales it to the screen width (fitWidth), anchored at the top.
 **/
class AuthHeaderPattern extends StatelessWidget {
  const AuthHeaderPattern({super.key});

  // Figma geometry (design px) inside the 375 px wide frame.
  static const double _canvasWidth = 375;
  static const Rect _art = Rect.fromLTWH(-130, -141, 604.5, 497.5);

  /*
   * build - ExcludeSemantics: purely decorative, hide from screen readers.
   **/
  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: _canvasWidth,
          height: AppSizes.authHeaderHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fromRect(
                rect: _art,
                child: SvgPicture.asset(
                  AppAssets.authHeaderPattern,
                  fit: BoxFit.fill,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
