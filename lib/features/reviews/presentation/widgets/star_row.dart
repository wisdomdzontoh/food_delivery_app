/*
 * star_row.dart - read-only 1-5 star display.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * StarRow - announces "4 out of 5 stars" to screen readers.
 **/
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = AppSizes.md});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$stars out of 5 stars',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }
}
