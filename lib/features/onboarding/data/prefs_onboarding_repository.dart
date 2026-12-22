/*
 * prefs_onboarding_repository.dart - OnboardingRepository backed by
 * on-device key-value storage, plus the provider that exposes it.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:food_delivery_app/core/storage/shared_preferences_provider.dart';
import 'package:food_delivery_app/core/storage/storage_keys.dart';
import 'package:food_delivery_app/features/onboarding/domain/onboarding_repository.dart';

/*
 * onboardingRepositoryProvider - screens read the repository from here;
 * tests override it with a fake. ref.watch wires in its dependency.
 **/
final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => PrefsOnboardingRepository(ref.watch(sharedPreferencesProvider)),
);

/*
 * PrefsOnboardingRepository - reads are synchronous because
 * SharedPreferencesWithCache loaded everything at startup.
 **/
class PrefsOnboardingRepository implements OnboardingRepository {
  const PrefsOnboardingRepository(this._preferences);

  final SharedPreferencesWithCache _preferences;

  @override
  bool get isCompleted =>
      _preferences.getBool(StorageKeys.onboardingCompleted) ?? false;

  @override
  Future<void> markCompleted() =>
      _preferences.setBool(StorageKeys.onboardingCompleted, true);
}
