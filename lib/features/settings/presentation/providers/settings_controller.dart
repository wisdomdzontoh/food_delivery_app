/*
 * settings_controller.dart - current settings; every change is saved.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/settings/data/prefs_settings_repository.dart';
import 'package:food_delivery_app/features/settings/domain/app_settings.dart';

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/*
 * SettingsController - updates the screen first (instant toggle),
 * then persists in the background.
 **/
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsRepositoryProvider).load();

  Future<void> save(AppSettings next) {
    state = next;
    return ref.read(settingsRepositoryProvider).save(next);
  }
}
