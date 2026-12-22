/*
 * primary_button.dart - the app's full-width orange call-to-action.
 * Its look comes from AppTheme.elevatedButtonTheme; this widget adds
 * the uppercase label convention and a loading state.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * PrimaryButton - themed ElevatedButton.
 * While [isLoading] it shows a spinner and ignores taps (stops double
 * submissions) but keeps its enabled colour. A null onPressed
 * disables it visibly (faded).
 **/
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /*
   * build - swaps the label for a spinner; Semantics keeps the button
   * understandable to screen readers while loading.
   **/
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isLoading ? '$label, loading' : null,
      child: IgnorePointer(
        ignoring: isLoading,
        child: ElevatedButton(
          onPressed: onPressed,
          child: isLoading
              ? const SizedBox.square(
                  dimension: AppSizes.progressSize,
                  child: CircularProgressIndicator(
                    strokeWidth: AppSizes.progressStroke,
                    color: AppColors.white,
                  ),
                )
              : Text(label.toUpperCase()),
        ),
      ),
    );
  }
}
