/*
 * app_theme.dart - assembles the design tokens into one ThemeData.
 * Widgets read styling from the theme, so screens stay free of
 * hard-coded colours, fonts and shapes.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * AppTheme - exposes the app's themes (only light for now).
 **/
abstract final class AppTheme {
  /*
   * light - the light theme, built once and reused for the app's lifetime.
   **/
  static final ThemeData light = ThemeData(
    fontFamily: AppTextStyles.fontFamily,
    scaffoldBackgroundColor: AppColors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.textPrimary,
      error: AppColors.error,
    ),
    textTheme: _textTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
    textButtonTheme: _textButtonTheme,
    inputDecorationTheme: _inputDecorationTheme,
    checkboxTheme: _checkboxTheme,
    snackBarTheme: _snackBarTheme,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primary,
    ),
  );

  /*
   * _textTheme - maps our named text styles onto Material's text roles.
   **/
  static const TextTheme _textTheme = TextTheme(
    headlineLarge: AppTextStyles.displayTitle,
    headlineMedium: AppTextStyles.headline,
    titleLarge: AppTextStyles.sectionTitle,
    bodyLarge: AppTextStyles.body,
    bodyMedium: AppTextStyles.bodySmall,
    labelLarge: AppTextStyles.button,
    labelMedium: AppTextStyles.label,
    labelSmall: AppTextStyles.caption,
  );

  /*
   * _elevatedButtonTheme - full-width orange primary button from Figma;
   * faded orange when disabled (e.g. VERIFY before the code is full).
   **/
  static final ElevatedButtonThemeData _elevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.primaryDisabled,
      disabledForegroundColor: AppColors.white,
      elevation: 0,
      minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
      textStyle: AppTextStyles.button,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
    ),
  );

  /*
   * _textButtonTheme - low-emphasis text actions such as "Skip".
   **/
  static final TextButtonThemeData _textButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.textBody,
      textStyle: AppTextStyles.body,
    ),
  );

  /*
   * _inputDecorationTheme - filled, borderless fields with rounded corners;
   * orange outline on focus, red outline on validation error.
   **/
  static final InputDecorationThemeData _inputDecorationTheme =
      InputDecorationThemeData(
    filled: true,
    fillColor: AppColors.inputFill,
    hintStyle: AppTextStyles.hint,
    errorStyle: AppTextStyles.error,
    errorMaxLines: 2,
    // Padding (not a min height) sets the 62 px field, so error text
    // can appear below without squashing the field.
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSizes.inputPaddingH,
      vertical: AppSizes.inputPaddingV,
    ),
    border: _fieldBorder(AppColors.inputFill),
    enabledBorder: _fieldBorder(AppColors.inputFill),
    focusedBorder: _fieldBorder(AppColors.primary),
    errorBorder: _fieldBorder(AppColors.error),
    focusedErrorBorder: _fieldBorder(AppColors.error),
  );

  /*
   * _checkboxTheme - 20 px rounded box with a light border (Figma).
   **/
  static final CheckboxThemeData _checkboxTheme = CheckboxThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusXs),
    ),
    side: const BorderSide(
      color: AppColors.border,
      width: AppSizes.checkboxBorder,
    ),
    // WidgetStateProperty: a value that depends on state (selected, ...)
    fillColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? AppColors.primary
          : AppColors.white,
    ),
    checkColor: const WidgetStatePropertyAll(AppColors.white),
  );

  /*
   * _snackBarTheme - floating dark toast for errors and notices.
   **/
  static final SnackBarThemeData _snackBarTheme = SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: AppColors.dark,
    contentTextStyle: AppTextStyles.bodySmall.copyWith(
      color: AppColors.white,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
    ),
  );

  /*
   * _fieldBorder - rounded outline for text fields in the given colour.
   **/
  static OutlineInputBorder _fieldBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      borderSide: BorderSide(color: color),
    );
  }
}
