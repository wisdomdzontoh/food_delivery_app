/*
 * courier_card.dart - courier photo, name, call and chat buttons.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/circle_icon_button.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * CourierCard - pushes the call / chat screens with the Courier.
 **/
class CourierCard extends StatelessWidget {
  const CourierCard({super.key, required this.orderId, required this.courier});

  final String orderId;
  final Courier courier;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return Row(
      children: [
        AppNetworkImage(
          url: courier.photoUrl,
          width: AppSizes.avatarMd,
          height: AppSizes.avatarMd,
          borderRadius: BorderRadius.circular(AppSizes.radiusPill),
          semanticLabel: 'Photo of ${courier.name}',
        ),
        const SizedBox(width: AppSizes.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(courier.name, style: AppTextStyles.sectionTitle),
              Text(
                'Courier',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
        CircleIconButton(
          icon: Icons.call,
          tooltip: 'Call ${courier.name}',
          background: AppColors.primary,
          foreground: AppColors.white,
          onPressed: () =>
              navigator.pushNamed(AppRoutes.courierCall, arguments: courier),
        ),
        const SizedBox(width: AppSizes.sm),
        OutlinedButton(
          onPressed: () =>
              navigator.pushNamed(
                AppRoutes.courierChat,
                arguments: (orderId: orderId, courier: courier),
              ),
          style: OutlinedButton.styleFrom(
            shape: const CircleBorder(),
            side: const BorderSide(color: AppColors.primary),
            fixedSize: const Size.square(AppSizes.iconButton),
            minimumSize: const Size.square(AppSizes.iconButton),
            padding: EdgeInsets.zero,
          ),
          child: Semantics(
            label: 'Message ${courier.name}',
            child: const Icon(
              Icons.chat_bubble_outline,
              color: AppColors.primary,
              size: AppSizes.md + AppSizes.xs,
            ),
          ),
        ),
      ],
    );
  }
}
