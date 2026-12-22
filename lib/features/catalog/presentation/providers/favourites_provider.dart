/*
 * favourites_provider.dart - ids of dishes the user hearted, synced
 * with the server.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/auth/presentation/providers/session_provider.dart';
import 'package:food_delivery_app/features/catalog/data/supabase_favourites_repository.dart';

final favouritesProvider = NotifierProvider<Favourites, Set<String>>(
  Favourites.new,
);

/*
 * Favourites - stays a plain Set (hearts read it synchronously).
 * Loads in the background; toggles are optimistic and rolled back if
 * the server refuses.
 **/
class Favourites extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    // Rebuild (and reload) whenever the signed-in user changes.
    final userId = ref.watch(sessionUserIdProvider);
    if (userId != null) unawaited(_load());
    return const {};
  }

  Future<void> _load() async {
    try {
      final ids = await ref.read(favouritesRepositoryProvider).fetchIds();
      if (ref.mounted) state = ids;
    } catch (_) {
      // Hearts just show empty; the next launch retries.
    }
  }

  /*
   * toggle - returns true when the dish is now a favourite.
   **/
  bool toggle(String foodId) {
    final previous = state;
    final added = !previous.contains(foodId);
    state = added ? {...previous, foodId} : ({...previous}..remove(foodId));
    unawaited(_persist(foodId, added, previous));
    return added;
  }

  Future<void> _persist(String foodId, bool added, Set<String> previous) async {
    final repo = ref.read(favouritesRepositoryProvider);
    try {
      added ? await repo.add(foodId) : await repo.remove(foodId);
    } catch (_) {
      if (ref.mounted) state = previous;
    }
  }
}
