/*
 * app_text_styles.dart - typography tokens using the Sen font.
 * Sizes and weights match the text styles in the Figma design.
 **/
import 'package:flutter/painting.dart';

import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * AppTextStyles - every text style used across the app.
 **/
abstract final class AppTextStyles {
  static const String fontFamily = 'Sen';

  // 30 Bold - big screen titles ("Log In", "Sign Up")
  static const TextStyle displayTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // 20 Regular - section titles ("All Categories")
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: AppColors.textHeading,
  );

  // 16 Regular - paragraphs and subtitles
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textBody,
  );

  // 14 Regular - secondary text
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textBody,
  );

  // 14 Bold - button labels
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  // 13 Regular - form field labels ("EMAIL", "PASSWORD")
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textHeading,
  );

  // 12 Bold - small accent captions ("DELIVER TO")
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  // 14 Regular - placeholder text inside inputs
  static const TextStyle hint = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
  );
}