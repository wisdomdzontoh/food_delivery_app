/*
 * rate_order_sheet.dart - star rating + comment for a finished order.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * RatingInput - what the sheet returns.
 **/
typedef RatingInput = ({int stars, String comment});

/*
 * RateOrderSheet - [show] resolves to the rating (or null if closed).
 **/
class RateOrderSheet extends StatefulWidget {
  const RateOrderSheet({super.key, required this.order});

  final Order order;

  static Future<RatingInput?> show(BuildContext context, Order order) {
    return showModalBottomSheet<RatingInput>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (_) => RateOrderSheet(order: order),
    );
  }

  @override
  State<RateOrderSheet> createState() => _RateOrderSheetState();
}

class _RateOrderSheetState extends State<RateOrderSheet> {
  int _stars = 0;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Lift the sheet above the keyboard while typing the comment.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        0,
        AppSizes.screenPadding,
        AppSizes.lg + keyboard,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'How was ${widget.order.restaurantName}?',
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: AppSizes.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i star${i == 1 ? '' : 's'}',
                  isSelected: i <= _stars,
                  onPressed: () => setState(() => _stars = i),
                  icon: const Icon(Icons.star_outline_rounded),
                  selectedIcon: const Icon(Icons.star_rounded),
                  iconSize: AppSizes.xl + AppSizes.xs,
                  color: AppColors.primary,
                ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          TextField(
            controller: _comment,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            style: AppTextStyles.input,
            decoration: const InputDecoration(
              hintText: 'Tell us more (optional)',
            ),
          ),
          const SizedBox(height: AppSizes.lg),
          PrimaryButton(
            label: 'Submit',
            onPressed: _stars == 0
                ? null
                : () => Navigator.of(
                    context,
                  ).pop((stars: _stars, comment: _comment.text)),
          ),
        ],
      ),
    );
  }
}
