/*
 * remember_me_checkbox.dart - checkbox with a tappable "Remember me" label.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * RememberMeCheckbox - controlled widget: the parent owns [value] and
 * updates it in [onChanged] (same pattern as Flutter's own Checkbox).
 **/
class RememberMeCheckbox extends StatelessWidget {
  const RememberMeCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  /*
   * build - MergeSemantics reads box + label as one control; InkWell
   * makes the label tappable too.
   **/
  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(AppSizes.radiusXs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: AppSizes.minTapTarget,
              child: Checkbox(
                value: value,
                onChanged: (checked) => onChanged(checked ?? false),
              ),
            ),
            const Text('Remember me', style: AppTextStyles.labelMuted),
          ],
        ),
      ),
    );
  }
}
