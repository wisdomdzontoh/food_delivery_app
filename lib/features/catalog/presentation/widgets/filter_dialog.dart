/*
 * filter_dialog.dart - "Filter your search" popup: offers, delivery
 * time, price band and minimum rating.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/core/widgets/selectable_pill.dart';
import 'package:food_delivery_app/features/catalog/domain/filter_options.dart';
import 'package:food_delivery_app/features/catalog/domain/restaurant.dart';

/*
 * FilterDialog - edits a local copy and returns it from [show] only
 * when FILTER is tapped (closing returns null = keep old filters).
 **/
class FilterDialog extends StatefulWidget {
  const FilterDialog({super.key, required this.initial, this.showOffers = true});

  final FilterOptions initial;
  final bool showOffers;

  /*
   * show - resolves to the new options, or null if dismissed.
   **/
  static Future<FilterOptions?> show(
    BuildContext context, {
    required FilterOptions initial,
    bool showOffers = true,
  }) {
    return showDialog<FilterOptions>(
      context: context,
      barrierColor: AppColors.overlay,
      builder: (_) => FilterDialog(initial: initial, showOffers: showOffers),
    );
  }

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late FilterOptions _options = widget.initial;

  /*
   * _toggleOffer - multi-select.
   **/
  void _toggleOffer(ServiceOffer offer) {
    final next = {..._options.offers};
    if (!next.remove(offer)) next.add(offer);
    setState(() => _options = _options.copyWith(offers: next));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.all(AppSizes.md),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusSheet),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg - AppSizes.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter your search',
                    style: AppTextStyles.appBarTitle,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _options = FilterOptions.none),
                  child: const Text('Reset'),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.iconButtonFill,
                  ),
                ),
              ],
            ),
            if (widget.showOffers) ...[
              const _Label('OFFERS'),
              Wrap(
                spacing: AppSizes.md - AppSizes.xs,
                runSpacing: AppSizes.sm,
                children: [
                  for (final offer in ServiceOffer.values)
                    SelectablePill(
                      label: offer.label,
                      selected: _options.offers.contains(offer),
                      onTap: () => _toggleOffer(offer),
                    ),
                ],
              ),
            ],
            const _Label('DELIVER TIME'),
            Wrap(
              spacing: AppSizes.md,
              runSpacing: AppSizes.sm,
              children: [
                for (final time in DeliveryTime.values)
                  SelectablePill(
                    label: time.label,
                    selected: _options.deliveryTime == time,
                    onTap: () => setState(
                      () => _options = _options.deliveryTime == time
                          ? _options.copyWith(clearDeliveryTime: true)
                          : _options.copyWith(deliveryTime: time),
                    ),
                  ),
              ],
            ),
            const _Label('PRICING'),
            Wrap(
              spacing: AppSizes.sm + 3,
              children: [
                for (var tier = 1; tier <= 3; tier++)
                  SelectablePill(
                    label: r'$' * tier,
                    square: true,
                    semanticLabel: 'Price level $tier of 3',
                    selected: _options.priceTier == tier,
                    onTap: () => setState(() {
                      final t = tier;
                      _options = _options.priceTier == t
                          ? _options.copyWith(clearPriceTier: true)
                          : _options.copyWith(priceTier: t);
                    }),
                  ),
              ],
            ),
            const _Label('RATING'),
            Wrap(
              spacing: AppSizes.sm + 3,
              children: [
                for (var stars = 1; stars <= 5; stars++)
                  SelectablePill(
                    label: '',
                    icon: Icons.star_rounded,
                    square: true,
                    semanticLabel: '$stars stars and up',
                    selected: (_options.minRating ?? 0) >= stars,
                    onTap: () => setState(
                      () => _options = _options.minRating == stars
                          ? _options.copyWith(clearMinRating: true)
                          : _options.copyWith(minRating: stars),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.xl),
            PrimaryButton(
              label: 'Filter',
              onPressed: () => Navigator.of(context).pop(_options),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _Label - small uppercase group title.
 **/
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.lg, bottom: AppSizes.md - 4),
      child: Text(text, style: AppTextStyles.label),
    );
  }
}
