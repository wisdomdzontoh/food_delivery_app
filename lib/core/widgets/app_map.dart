/*
 * app_map.dart - the app's map (tracking, address picker), built on
 * flutter_map with OpenStreetMap tiles.
 * Production note: OSM's public tile server is for light use only;
 * before launch point [_tileUrl] at a paid tile provider (MapTiler,
 * Stadia, Mapbox) with an API key. Attribution must stay visible.
 **/
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';

/*
 * AppMap - [layers] are drawn above the tiles (route, markers).
 * Rotation is disabled: a rotated map confuses most users.
 **/
class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    required this.center,
    this.zoom = 15,
    this.layers = const [],
    this.controller,
    this.onMoved,
  });

  static const String _tileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  // OSM's policy requires apps to identify themselves.
  static const String _userAgent = 'com.wisdomdzontoh.food_delivery_app';

  final LatLng center;
  final double zoom;
  final List<Widget> layers;
  final MapController? controller;
  // Called with the new centre whenever the user drags the map.
  final ValueChanged<LatLng>? onMoved;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onPositionChanged: onMoved == null
            ? null
            : (MapCamera camera, bool hasGesture) {
                if (hasGesture) onMoved!(camera.center);
              },
      ),
      children: [
        TileLayer(urlTemplate: _tileUrl, userAgentPackageName: _userAgent),
        ...layers,
        // Plain widget (not flutter_map's material attribution widget,
        // which expects the SDK Material library).
        const Align(
          alignment: Alignment.bottomRight,
          child: _Attribution(),
        ),
      ],
    );
  }
}

/*
 * _Attribution - required "(c) OpenStreetMap contributors" label.
 **/
class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSizes.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.xs + 2,
        vertical: 2,
      ),
      color: AppColors.white.withValues(alpha: 0.8),
      child: Text(
        '\u00A9 OpenStreetMap contributors',
        style: AppTextStyles.label.copyWith(fontSize: 10),
      ),
    );
  }
}

/*
 * MapPin - round marker used for restaurant / home / courier.
 **/
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.size = AppSizes.avatarSm,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 3),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 10),
        ],
      ),
      child: Icon(icon, color: AppColors.white, size: size * 0.5),
    );
  }
}
