/*
 * search_input.dart - the editable search field with a clear button.
 **/
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * SearchInput - ValueListenableBuilder shows the clear button only
 * while there is text, without rebuilding the parent screen.
 **/
class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    this.focusNode,
    this.hintText = 'Search dishes, restaurants',
    this.autofocus = true,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final String hintText;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: AppTextStyles.input,
      decoration: InputDecoration(
        hintText: hintText,
        fillColor: AppColors.searchFill,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
          child: SvgPicture.asset(AppAssets.iconSearch),
        ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                  icon: const CircleAvatar(
                    radius: AppSizes.sm + AppSizes.xs,
                    backgroundColor: AppColors.iconMuted,
                    child: Icon(
                      Icons.close,
                      size: AppSizes.md - 2,
                      color: AppColors.white,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
