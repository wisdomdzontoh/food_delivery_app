/*
 * geolocator_location_service.dart - LocationService using the
 * geolocator plugin (Android + iOS permission APIs behind one API).
 * Permission texts live in AndroidManifest.xml and Info.plist.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:food_delivery_app/features/location/domain/location_service.dart';

/*
 * locationServiceProvider - overridden with a fake in tests.
 **/
final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);

/*
 * GeolocatorLocationService - maps plugin results to LocationAccess.
 **/
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  /*
   * requestAccess - checks first so users who already answered are not
   * shown the system dialog again (the OS would ignore it anyway).
   **/
  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine => LocationAccess.denied,
    };
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
