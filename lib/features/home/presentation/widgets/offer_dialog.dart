/*
 * offer_dialog.dart - the "Hurry Offers!" coupon popup over Home.
 **/
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';

/*
 * OfferDialog - [show] presents it; tapping the code copies it.
 **/
class OfferDialog extends StatelessWidget {
  const OfferDialog({
    super.key,
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  static const double _maxWidth = 327;
  static const double _radius = 35;

  /*
   * show - barrierColor dims Home like the Figma overlay.
   **/
  static Future<void> show(
    BuildContext context, {
    required String code,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.overlay,
      builder: (_) => OfferDialog(code: code, message: message),
    );
  }

  /*
   * _copy - puts the code on the clipboard for checkout.
   **/
  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) AppSnackBar.show(context, 'Code $code copied');
  }

  @override
  Widget build(BuildContext context) {
    final white = AppTextStyles.body.copyWith(color: AppColors.white);
    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.all(AppSizes.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.offerStart, AppColors.offerEnd],
                ),
              ),
              child: Stack(
                children: [
                  ..._decorations(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.lg, AppSizes.xxl, AppSizes.lg, AppSizes.xl,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Hurry Offers!',
                          style: AppTextStyles.displayTitle.copyWith(
                            color: AppColors.white,
                            fontSize: 41,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xl),
                        Semantics(
                          button: true,
                          hint: 'Copies the code',
                          child: InkWell(
                            onTap: () => _copy(context),
                            child: Text(
                              '#$code',
                              style: AppTextStyles.displayTitle.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.lg),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: white,
                        ),
                        const SizedBox(height: AppSizes.xl),
                        SizedBox(
                          width: double.infinity,
                          height: AppSizes.buttonHeight - AppSizes.xs,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: const BorderSide(
                                color: AppColors.white,
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusMd,
                                ),
                              ),
                              textStyle: AppTextStyles.button,
                            ),
                            child: const Text('GOT IT'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -AppSizes.md,
              right: -AppSizes.sm,
              child: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, size: AppSizes.md + AppSizes.xs),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryPale,
                  foregroundColor: AppColors.primary,
                  fixedSize: const Size.square(AppSizes.iconButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /*
   * _decorations - translucent circles, like the Figma background.
   **/
  List<Widget> _decorations() {
    Widget circle(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white.withValues(alpha: 0.12),
      ),
    );
    return [
      Positioned(top: -60, left: -50, child: circle(170)),
      Positioned(bottom: -70, right: -40, child: circle(200)),
      Positioned(top: 90, right: 30, child: circle(26)),
      Positioned(bottom: 120, left: 24, child: circle(14)),
    ];
  }
}
