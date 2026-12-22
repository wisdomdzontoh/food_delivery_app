/*
 * brand_logo.dart - simple drawn marks for each payment method.
 * Drawn in code (no image files) until official brand assets are
 * added under their usage guidelines.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/features/checkout/domain/payment_method.dart';

/*
 * BrandLogo - [height] scales every variant.
 **/
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.method, this.height = 24});

  final PaymentMethodType method;
  final double height;

  @override
  Widget build(BuildContext context) {
    return switch (method) {
      PaymentMethodType.cash => Icon(
          Icons.payments_outlined,
          size: height * 1.2,
          color: AppColors.success,
        ),
      PaymentMethodType.visa => Text(
          'VISA',
          style: AppTextStyles.price.copyWith(
            fontSize: height * 0.8,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w800,
            color: AppColors.visaBlue,
            letterSpacing: 1,
          ),
        ),
      PaymentMethodType.mastercard => SizedBox(
          width: height * 1.6,
          height: height,
          child: Stack(
            children: [
              _circle(AppColors.mastercardRed, Alignment.centerLeft),
              _circle(
                AppColors.mastercardYellow.withValues(alpha: 0.9),
                Alignment.centerRight,
              ),
            ],
          ),
        ),
      PaymentMethodType.paypal => Text.rich(
          TextSpan(
            style: AppTextStyles.price.copyWith(
              fontSize: height * 0.7,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w800,
            ),
            children: const [
              TextSpan(
                text: 'Pay',
                style: TextStyle(color: AppColors.paypalBlue),
              ),
              TextSpan(
                text: 'Pal',
                style: TextStyle(color: AppColors.paypalLightBlue),
              ),
            ],
          ),
        ),
    };
  }

  /*
   * _circle - one of Mastercard's two overlapping discs.
   **/
  Widget _circle(Color color, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: height,
        height: height,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/*
 * BrandTileSize - shared size for the method tiles.
 **/
abstract final class BrandTileSize {
  static const double width = 85;
  static const double height = 72;
  static const double check = AppSizes.lg;
}
