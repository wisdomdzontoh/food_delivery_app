/*
 * main.dart - entry point of the Food Delivery app.
 * Opens the async services the app needs, then starts the UI.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:food_delivery_app/app/app.dart';
import 'package:food_delivery_app/core/storage/shared_preferences_provider.dart';
import 'package:food_delivery_app/core/storage/storage_keys.dart';

/*
 * main - async so we can await storage before the first frame.
 * ensureInitialized() is required before using plugins pre-runApp.
 * ProviderScope stores every Riverpod provider's state for the app.
 **/
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: StorageKeys.all,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const FoodApp(),
    ),
  );
}
