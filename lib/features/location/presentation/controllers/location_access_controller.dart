/*
 * location_access_controller.dart - runs the permission request and
 * exposes loading / result to the Location Access screen.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/location/data/geolocator_location_service.dart';
import 'package:food_delivery_app/features/location/domain/location_service.dart';

/*
 * locationAccessControllerProvider - autoDispose: state is only
 * meaningful while the screen is open.
 **/
final locationAccessControllerProvider =
    AsyncNotifierProvider.autoDispose<LocationAccessController, void>(
      LocationAccessController.new,
    );

/*
 * LocationAccessController - AsyncValue<void> drives the spinner;
 * the outcome is returned to the screen, which decides what to show.
 **/
class LocationAccessController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /*
   * request - null when a request is already running or it failed.
   **/
  Future<LocationAccess?> request() async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final result = await ref.read(locationServiceProvider).requestAccess();
      if (ref.mounted) state = const AsyncData(null);
      return result;
    } catch (error, stack) {
      if (ref.mounted) state = AsyncError(error, stack);
      return null;
    }
  }
}
