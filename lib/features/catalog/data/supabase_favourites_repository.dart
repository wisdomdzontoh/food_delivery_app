/*
 * supabase_favourites_repository.dart - public.favourites rows.
 * user_id defaults to auth.uid() in SQL and RLS restricts every query
 * to the caller, so no user id is sent from the app.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/features/catalog/domain/favourites_repository.dart';

final favouritesRepositoryProvider = Provider<FavouritesRepository>(
  (ref) => SupabaseFavouritesRepository(ref.watch(supabaseClientProvider)),
);

/*
 * SupabaseFavouritesRepository - add is an upsert so double taps
 * never fail on the primary key.
 **/
class SupabaseFavouritesRepository implements FavouritesRepository {
  const SupabaseFavouritesRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Set<String>> fetchIds() => supabaseGuard(() async {
    final rows = await _client.from('favourites').select('food_id');
    return {for (final r in rows) r['food_id'] as String};
  });

  @override
  Future<void> add(String foodId) => supabaseGuard(
    () => _client
        .from('favourites')
        .upsert(
          {'food_id': foodId},
          onConflict: 'user_id,food_id',
          ignoreDuplicates: true,
        ),
  );

  @override
  Future<void> remove(String foodId) => supabaseGuard(
    () => _client.from('favourites').delete().eq('food_id', foodId),
  );
}
