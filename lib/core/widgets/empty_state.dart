/*
 * empty_state.dart - friendly message for empty lists and failed loads.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * EmptyState - icon in a pale orange circle, title, message, and an
 * optional action (e.g. "Retry" after a network error).
 **/
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /*
   * build - centred column, padded so long text wraps nicely.
   **/
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: AppSizes.xxl,
              backgroundColor: AppColors.primaryPale,
              child: Icon(icon, size: AppSizes.xxl, color: AppColors.primary),
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSizes.md),
              TextButton(
                onPressed: onAction,
                child: Text(actionLabel!, style: AppTextStyles.link),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
