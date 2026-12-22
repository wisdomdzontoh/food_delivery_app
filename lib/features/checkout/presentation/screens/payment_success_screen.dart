/*
 * payment_success_screen.dart - "Congratulations!" after paying.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/primary_button.dart';

/*
 * PaymentSuccessScreen - the check mark pops in with a spring curve.
 **/
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, required this.orderId});

  final String orderId;

  static const double _badge = 160;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            children: [
              const Spacer(flex: 2),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: AppDurations.medium,
                curve: Curves.elasticOut,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: const _SuccessBadge(size: _badge),
              ),
              const SizedBox(height: AppSizes.xxl),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  'Congratulations!',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.textHeading,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Text(
                'You successfully made a payment,\nenjoy our service!',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.textBody),
              ),
              const SizedBox(height: AppSizes.sm),
              Text('Order #$orderId', style: AppTextStyles.caption),
              const Spacer(flex: 3),
              PrimaryButton(
                label: 'Track order',
                onPressed: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.tracking,
                  arguments: orderId,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.home,
                  (_) => false,
                ),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/*
 * _SuccessBadge - layered orange circles with a white check.
 **/
class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.primaryPale,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: size * 0.7,
        height: size * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check_rounded,
          color: AppColors.white,
          size: size * 0.4,
        ),
      ),
    );
  }
}
