/*
 * main.dart - entry point of the Food Delivery app.
 * Opens the async services the app needs, then starts the UI.
 * Run with:  flutter run --dart-define-from-file=env/supabase.json
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/app/app.dart';
import 'package:food_delivery_app/core/backend/supabase_config.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/storage/shared_preferences_provider.dart';
import 'package:food_delivery_app/core/storage/storage_keys.dart';

/*
 * main - async so we can await storage and Supabase (which restores
 * the saved session) before the first frame.
 * ensureInitialized() is required before using plugins pre-runApp.
 * ProviderScope stores every Riverpod provider's state for the app.
 **/
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!SupabaseConfig.isConfigured) {
    runApp(const _MissingConfigApp());
    return;
  }

  final (preferences, _) = await (
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: StorageKeys.all,
      ),
    ),
    Supabase.initialize(
      url: SupabaseConfig.url,
      // The anon key and the newer publishable key are both public keys.
      publishableKey: SupabaseConfig.anonKey,
    ),
  ).wait;

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const FoodApp(),
    ),
  );
}

/*
 * _MissingConfigApp - shown instead of crashing when the build was
 * made without the Supabase keys.
 **/
class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.lg),
            child: Text(
              'Supabase is not configured.\n\n'
              'Run with --dart-define-from-file=env/supabase.json',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
