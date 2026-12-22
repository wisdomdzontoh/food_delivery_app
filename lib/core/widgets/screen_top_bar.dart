/*
 * screen_top_bar.dart - the Figma top row used on most inner screens:
 * back button, title, and optional actions on the right.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_back_button.dart';

/*
 * ScreenTopBar - a plain Row rather than AppBar: the design has no bar
 * background and puts the title beside (not centred over) the button.
 * [leading] replaces the back button (e.g. a close button).
 **/
class ScreenTopBar extends StatelessWidget {
  const ScreenTopBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.titleStyle = AppTextStyles.appBarTitle,
  });

  final String? title;
  final Widget? leading;
  final List<Widget> actions;
  final TextStyle titleStyle;

  /*
   * build - Semantics(header) lets screen readers jump to the title.
   **/
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding - AppSizes.xs,
        AppSizes.sm,
        AppSizes.screenPadding - AppSizes.xs,
        AppSizes.sm,
      ),
      child: Row(
        children: [
          leading ?? const AppBackButton(),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: titleStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
