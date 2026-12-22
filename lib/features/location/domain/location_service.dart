/*
 * location_service.dart - contract for asking the OS for location
 * access. Screens depend on this interface, so tests can fake it
 * (real GPS and permission dialogs cannot run in widget tests).
 **/

/*
 * LocationAccess - every outcome the screen must handle.
 **/
enum LocationAccess {
  granted,
  denied, // user said no; we may ask again later
  deniedForever, // only the system Settings app can change it now
  serviceDisabled, // the phone's location switch is off
}

/*
 * LocationService - thin wrapper around the platform plugin.
 **/
abstract interface class LocationService {
  Future<LocationAccess> requestAccess();

  Future<void> openAppSettings();

  Future<void> openLocationSettings();
}
