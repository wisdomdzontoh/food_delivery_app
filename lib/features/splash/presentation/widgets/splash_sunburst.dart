/*
 * splash_sunburst.dart - the orange/grey ray decoration of Splash Page_02.
 * Rebuilds the Figma frame (375 x 812) as a fixed canvas, then scales
 * that canvas to cover any phone size with FittedBox.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';

/*
 * SplashSunburst - full-screen decorative background, ignores taps.
 **/
class SplashSunburst extends StatelessWidget {
  const SplashSunburst({super.key});

  // Figma geometry (design px). Only valid inside the 375 x 812 canvas.
  static const Size _canvas = Size(375, 812);
  static const Rect _frame = Rect.fromLTWH(-40, -121, 593, 1079);
  static const Rect _art = Rect.fromLTWH(-47, -100, 1226, 740);

  /*
   * build - canvas -> rotated frame -> SVG, mirroring Figma's layers.
   * FittedBox(cover) scales the canvas; ClipRect trims the overflow.
   **/
  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox.fromSize(
          size: _canvas,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fromRect(
                rect: _frame,
                // quarterTurns: 1 = rotate 90 degrees clockwise, like Figma
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fromRect(
                        rect: _art,
                        child: SvgPicture.asset(
                          AppAssets.splashSunburst,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
