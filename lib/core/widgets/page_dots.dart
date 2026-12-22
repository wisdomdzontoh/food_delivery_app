/*
 * page_dots.dart - row of dots showing the current page of a pager.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * PageDots - draws [count] dots; the one at [currentIndex] stretches
 * into an orange pill. Stateless: the parent owns the index.
 **/
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  /*
   * build - AnimatedContainer tweens width and colour by itself
   * whenever the values passed in change.
   **/
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${currentIndex + 1} of $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.dotSpacing,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: AppDurations.fast,
              curve: Curves.easeOut,
              width: i == currentIndex
                  ? AppSizes.dotActiveWidth
                  : AppSizes.dotSize,
              height: AppSizes.dotSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                color: i == currentIndex
                    ? AppColors.primary
                    : AppColors.primaryPale,
              ),
            ),
        ],
      ),
    );
  }
}
