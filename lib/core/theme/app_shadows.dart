/*
 * app_shadows.dart - elevation tokens (soft drop shadows).
 **/
import 'package:flutter/painting.dart';

import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * AppShadows - reusable BoxShadow lists for BoxDecoration.boxShadow.
 **/
abstract final class AppShadows {
  // Large soft shadow under hero cards and images
  static const List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.shadow,
      blurRadius: 30,
      offset: Offset(0, 14),
    ),
  ];
}
