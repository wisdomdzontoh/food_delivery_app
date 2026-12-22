/*
 * theme_preview_screen.dart - TEMPORARY screen to check the design system.
 * Shows titles, text, a field, a button and the palette on a real device.
 * Delete once the real splash screen replaces it.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * ThemePreviewScreen - renders sample widgets using the app theme.
 **/
class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  // Preview-only swatch size; not a design token, so it stays private here.
  static const double _swatchSize = 48;

  static const List<Color> _palette = [
    AppColors.primary,
    AppColors.primaryLight,
    AppColors.dark,
    AppColors.textHeading,
    AppColors.textBody,
    AppColors.textHint,
    AppColors.inputFill,
    AppColors.iconButtonFill,
  ];

  /*
   * build - lays out the samples in a scrollable column.
   **/
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          children: [
            Text('Food Delivery App', style: textTheme.headlineLarge),
            const SizedBox(height: AppSizes.sm),
            Text(
              'Please sign in to your existing account',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSizes.lg),
            Text('EMAIL', style: textTheme.labelMedium),
            const SizedBox(height: AppSizes.sm),
            const TextField(
              decoration: InputDecoration(hintText: 'example@gmail.com'),
            ),
            const SizedBox(height: AppSizes.lg),
            ElevatedButton(
              onPressed: () {},
              child: const Text('LOG IN'),
            ),
            const SizedBox(height: AppSizes.xl),
            Text('All Categories', style: textTheme.titleLarge),
            const SizedBox(height: AppSizes.md),
            Wrap(
              spacing: AppSizes.sm,
              runSpacing: AppSizes.sm,
              children: [
                for (final color in _palette)
                  Container(
                    width: _swatchSize,
                    height: _swatchSize,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}