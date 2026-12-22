/*
 * legal_screen.dart - renders a LegalDocument as headed sections.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/settings/domain/legal_document.dart';

/*
 * LegalScreen - plain scrolling text.
 **/
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(title: document.title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: [
                  for (final (heading, body) in document.sections) ...[
                    Text(heading, style: AppTextStyles.cardTitle),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      body,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textBody,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: AppSizes.lg),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
