/*
 * location_access_screen.dart - asks for location after sign-in, so
 * nearby restaurants and the delivery address can be filled in.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_assets.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/state/async_error_listener.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/image_urls.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/core/widgets/app_snack_bar.dart';
import 'package:food_delivery_app/features/location/data/geolocator_location_service.dart';
import 'package:food_delivery_app/features/location/domain/location_service.dart';
import 'package:food_delivery_app/features/location/presentation/controllers/location_access_controller.dart';

/*
 * LocationAccessScreen - the user can always continue without
 * location (app stores reject apps that block on a permission).
 **/
class LocationAccessScreen extends ConsumerWidget {
  const LocationAccessScreen({super.key});

  static const String _photo = 'photo-1617347454431-f49d7ff5c3b1';
  static const double _artWidth = 206;
  static const double _artHeight = 250;
  static const double _artRadius = 90;

  /*
   * _goHome - replaces the whole stack: Back must not return here.
   **/
  void _goHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  /*
   * _request - asks the OS, then reacts to each outcome.
   **/
  Future<void> _request(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(locationAccessControllerProvider.notifier)
        .request();
    if (result == null || !context.mounted) return;

    final service = ref.read(locationServiceProvider);
    switch (result) {
      case LocationAccess.granted:
        _goHome(context);
      case LocationAccess.denied:
        AppSnackBar.show(
          context,
          'No problem. You can set your address manually.',
        );
        _goHome(context);
      case LocationAccess.deniedForever:
        await _showSettingsDialog(
          context,
          message: 'Location is blocked for this app. Allow it in Settings.',
          onOpen: service.openAppSettings,
        );
      case LocationAccess.serviceDisabled:
        await _showSettingsDialog(
          context,
          message: 'Location services are turned off on this phone.',
          onOpen: service.openLocationSettings,
        );
    }
  }

  /*
   * _showSettingsDialog - only the Settings app can fix these cases.
   **/
  Future<void> _showSettingsDialog(
    BuildContext context, {
    required String message,
    required Future<void> Function() onOpen,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Turn on location'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onOpen();
            },
            child: const Text('Open Settings', style: AppTextStyles.link),
          ),
        ],
      ),
    );
  }

  /*
   * build - photo card, CTA with the pin icon, privacy caption.
   **/
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(locationAccessControllerProvider, context);
    final isLoading = ref.watch(locationAccessControllerProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.screenPadding,
          ),
          child: Column(
            children: [
              const Spacer(flex: 3),
              const _Artwork(
                url: _photo,
                width: _artWidth,
                height: _artHeight,
                radius: _artRadius,
              ),
              const Spacer(flex: 2),
              SizedBox(
                height: AppSizes.buttonHeight,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : () => _request(context, ref),
                  child: isLoading
                      ? const SizedBox.square(
                          dimension: AppSizes.progressSize,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.progressStroke,
                            color: AppColors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('ACCESS LOCATION'),
                            const SizedBox(width: AppSizes.md),
                            SvgPicture.asset(
                              AppAssets.iconMapPin,
                              width: AppSizes.xl,
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppSizes.xl),
              Text(
                'DFOOD WILL ACCESS YOUR LOCATION\nONLY WHILE USING THE APP',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.textBody),
              ),
              TextButton(
                onPressed: isLoading ? null : () => _goHome(context),
                child: const Text('Enter address manually'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

/*
 * _Artwork - courier photo in the Figma's tall rounded frame, with a
 * small pin badge to say "location".
 **/
class _Artwork extends StatelessWidget {
  const _Artwork({
    required this.url,
    required this.width,
    required this.height,
    required this.radius,
  });

  final String url;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppNetworkImage(
          url: ImageUrls.unsplash(url, width: 700),
          width: width,
          height: height,
          borderRadius: BorderRadius.circular(radius),
          semanticLabel: 'Courier delivering an order',
        ),
        const Positioned(
          right: -AppSizes.sm,
          bottom: AppSizes.lg,
          child: CircleAvatar(
            radius: AppSizes.xl,
            backgroundColor: AppColors.primary,
            child: Icon(
              Icons.location_on_rounded,
              color: AppColors.white,
              size: AppSizes.xl,
            ),
          ),
        ),
      ],
    );
  }
}
