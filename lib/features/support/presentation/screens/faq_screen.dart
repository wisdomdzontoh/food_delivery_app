/*
 * faq_screen.dart - searchable help centre with topic filters and a
 * contact-support card.
 **/
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_info.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/core/widgets/selectable_pill.dart';
import 'package:food_delivery_app/features/search/presentation/widgets/search_input.dart';
import 'package:food_delivery_app/features/support/data/faq_content.dart';
import 'package:food_delivery_app/features/support/domain/faq.dart';

/*
 * FaqScreen - local state only (query + topic): nothing to share.
 **/
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _search = TextEditingController();
  String _query = '';
  FaqTopic? _topic;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = [
      for (final f in faqContent)
        if ((_topic == null || f.topic == _topic) && f.matches(_query)) f,
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTopBar(title: 'FAQs'),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.sm,
                AppSizes.screenPadding,
                AppSizes.md,
              ),
              child: SearchInput(
                controller: _search,
                autofocus: false,
                hintText: 'Search help articles',
                onChanged: (v) => setState(() => _query = v),
                onSubmitted: (v) => setState(() => _query = v),
              ),
            ),
            SizedBox(
              height: AppSizes.sizeOption,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPadding,
                ),
                children: [
                  for (final topic in [null, ...FaqTopic.values]) ...[
                    SelectablePill(
                      label: topic?.label ?? 'All',
                      selected: _topic == topic,
                      onTap: () => setState(() => _topic = topic),
                    ),
                    const SizedBox(width: AppSizes.sm),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: [
                  if (results.isEmpty)
                    const EmptyState(
                      icon: Icons.help_outline,
                      title: 'No matching answers',
                      message: 'Try other words, or contact us below.',
                    )
                  else
                    for (final faq in results) _FaqTile(faq: faq),
                  const SizedBox(height: AppSizes.lg),
                  const _ContactCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _FaqTile - ExpansionTile opens the answer in place.
 **/
class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.faq});

  final Faq faq;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.sm + 2),
      child: ExpansionTile(
        shape: shape,
        collapsedShape: shape,
        backgroundColor: AppColors.inputFill,
        collapsedBackgroundColor: AppColors.inputFill,
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.textHint,
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSizes.md,
          0,
          AppSizes.md,
          AppSizes.md,
        ),
        expandedAlignment: Alignment.centerLeft,
        title: Text(
          faq.question,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textHeading,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          Text(
            faq.answer,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textBody,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/*
 * _ContactCard - email / phone; tapping copies (no mail plugin yet).
 **/
class _ContactCard extends StatelessWidget {
  const _ContactCard();

  Future<void> _copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) AppSnackBar.show(context, '$value copied');
  }

  @override
  Widget build(BuildContext context) {
    final white = AppTextStyles.bodySmall.copyWith(color: AppColors.white);
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusSheet),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.offerStart],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Still need help?',
            style: AppTextStyles.sectionTitle.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text('Our support team is here 24/7.', style: white),
          const SizedBox(height: AppSizes.md),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            children: [
              _ContactButton(
                icon: Icons.email_outlined,
                label: AppInfo.supportEmail,
                onTap: () => _copy(context, AppInfo.supportEmail),
              ),
              _ContactButton(
                icon: Icons.phone_outlined,
                label: AppInfo.supportPhone,
                onTap: () => _copy(context, AppInfo.supportPhone),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/*
 * _ContactButton - translucent white pill.
 **/
class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.2),
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.sm + 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.white, size: AppSizes.md + 2),
              const SizedBox(width: AppSizes.sm),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(color: AppColors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
