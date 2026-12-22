/*
 * tracking_map.dart - route line, restaurant and home pins, and a
 * courier marker gliding along the route.
 **/
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/widgets/app_map.dart';
import 'package:food_delivery_app/features/orders/domain/order.dart';

/*
 * TrackingMap - the courier animation stands in for live GPS until
 * the backend streams positions; the widget API stays the same.
 **/
class TrackingMap extends StatefulWidget {
  const TrackingMap({super.key, required this.route});

  final List<GeoPoint> route;

  @override
  State<TrackingMap> createState() => _TrackingMapState();
}

class _TrackingMapState extends State<TrackingMap>
    with SingleTickerProviderStateMixin {
  // vsync pauses the animation when the screen is not visible.
  late final AnimationController _courier = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  late final List<LatLng> _points = [
    for (final p in widget.route) LatLng(p.lat, p.lng),
  ];

  @override
  void dispose() {
    _courier.dispose();
    super.dispose();
  }

  /*
   * _pointAt - position at fraction [t] (0..1) along the polyline.
   **/
  LatLng _pointAt(double t) {
    if (_points.length < 2) return _points.first;
    final scaled = t * (_points.length - 1);
    final i = scaled.floor().clamp(0, _points.length - 2);
    final f = scaled - i;
    final a = _points[i];
    final b = _points[i + 1];
    return LatLng(
      a.latitude + (b.latitude - a.latitude) * f,
      a.longitude + (b.longitude - a.longitude) * f,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_points.isEmpty) return const ColoredBox(color: AppColors.inputFill);
    final centre = _pointAt(0.5);

    return AppMap(
      center: LatLng(centre.latitude - 0.004, centre.longitude),
      layers: [
        PolylineLayer(
          polylines: [
            Polyline(
              points: _points,
              color: AppColors.primary,
              strokeWidth: 4,
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _points.first,
              width: AppSizes.avatarSm,
              height: AppSizes.avatarSm,
              child: const MapPin(icon: Icons.storefront),
            ),
            Marker(
              point: _points.last,
              width: AppSizes.avatarSm,
              height: AppSizes.avatarSm,
              child: const MapPin(
                icon: Icons.home_rounded,
                color: AppColors.darkNavy,
              ),
            ),
          ],
        ),
        // Only this layer rebuilds on every animation tick.
        AnimatedBuilder(
          animation: _courier,
          builder: (_, _) => MarkerLayer(
            markers: [
              Marker(
                point: _pointAt(_courier.value),
                width: AppSizes.xl,
                height: AppSizes.xl,
                child: const MapPin(
                  icon: Icons.delivery_dining,
                  size: AppSizes.xl,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
