/*
 * favourites_provider.dart - ids of dishes the user hearted.
 * In memory until the backend stores favourites per account.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

final favouritesProvider = NotifierProvider<Favourites, Set<String>>(
  Favourites.new,
);

/*
 * Favourites - a Set (no duplicates, fast contains). A new Set is
 * assigned on every change so watchers rebuild.
 **/
class Favourites extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {'pizza-calzone', 'salmon-nigiri'};

  /*
   * toggle - returns true when the dish is now a favourite.
   **/
  bool toggle(String foodId) {
    final next = {...state};
    final added = next.add(foodId);
    if (!added) next.remove(foodId);
    state = next;
    return added;
  }
}
