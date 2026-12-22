/*
 * shared_preferences_provider.dart - exposes on-device storage to the app.
 * Riverpod Provider: a global, lazily created, overridable value.
 * Widgets and classes read it via `ref` instead of creating it
 * themselves, so tests can swap in fakes (dependency injection).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/*
 * sharedPreferencesProvider - storage is opened asynchronously in main()
 * before runApp, then injected with overrideWithValue. Reading it
 * without that override is a programming error, hence the throw.
 **/
final sharedPreferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);
