/*
 * prefs_settings_repository.dart - stores AppSettings on the device
 * (they are per-device choices, so no backend is needed).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:food_delivery_app/core/storage/shared_preferences_provider.dart';
import 'package:food_delivery_app/core/storage/storage_keys.dart';
import 'package:food_delivery_app/features/settings/domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

/*
 * SettingsRepository - reads are synchronous (cache loaded at start).
 **/
class SettingsRepository {
  const SettingsRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  /*
   * load - missing keys use AppSettings' defaults.
   **/
  AppSettings load() {
    const defaults = AppSettings();
    return AppSettings(
      pushNotifications:
          _prefs.getBool(StorageKeys.pushNotifications) ??
          defaults.pushNotifications,
      orderUpdates:
          _prefs.getBool(StorageKeys.orderUpdates) ?? defaults.orderUpdates,
      promoEmails:
          _prefs.getBool(StorageKeys.promoEmails) ?? defaults.promoEmails,
      language: AppLanguage.fromCode(_prefs.getString(StorageKeys.language)),
    );
  }

  /*
   * save - writes every field (four tiny writes).
   **/
  Future<void> save(AppSettings settings) async {
    await _prefs.setBool(
      StorageKeys.pushNotifications,
      settings.pushNotifications,
    );
    await _prefs.setBool(StorageKeys.orderUpdates, settings.orderUpdates);
    await _prefs.setBool(StorageKeys.promoEmails, settings.promoEmails);
    await _prefs.setString(StorageKeys.language, settings.language.code);
  }
}
