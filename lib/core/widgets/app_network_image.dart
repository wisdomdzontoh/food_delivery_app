/*
 * app_network_image.dart - every remote photo in the app goes through
 * this widget, so caching, loading and error looks are consistent.
 **/
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';

/*
 * AppNetworkImage - CachedNetworkImage keeps downloaded files on disk,
 * so scrolling back or reopening the app does not re-download them.
 * [borderRadius] clips the photo; [semanticLabel] is read by screen
 * readers (leave null for purely decorative photos).
 **/
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.semanticLabel,
    this.fallbackIcon = Icons.restaurant,
  });

  // Widget tests set this to false: they have no network or disk
  // cache plugin, so a plain placeholder is drawn instead.
  static bool loadImages = true;

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final String? semanticLabel;
  // Shown when [url] is empty or fails (e.g. Icons.person for avatars).
  final IconData fallbackIcon;

  /*
   * build - a flat grey box while loading (no spinner flicker on fast
   * networks) and a muted icon if the download fails.
   **/
  @override
  Widget build(BuildContext context) {
    if (!loadImages) {
      return SizedBox(
        width: width,
        height: height,
        child: const ColoredBox(color: AppColors.inputFill),
      );
    }
    final fallback = ColoredBox(
      color: AppColors.inputFill,
      child: Center(child: Icon(fallbackIcon, color: AppColors.iconMuted)),
    );
    final image = url.isEmpty
        ? fallback
        : CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: AppDurations.fast,
      placeholder: (_, _) => const ColoredBox(color: AppColors.inputFill),
      errorWidget: (_, _, _) => fallback,
    );

    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(width: width, height: height, child: image),
      ),
    );
  }
}
