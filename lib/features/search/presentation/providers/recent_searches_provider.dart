/*
 * recent_searches_provider.dart - the "Recent Keywords" chips.
 * In memory for now; persisting it is a change inside this file only.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

final recentSearchesProvider =
    NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);

/*
 * RecentSearches - newest first, no duplicates, at most [maxItems].
 **/
class RecentSearches extends Notifier<List<String>> {
  static const int maxItems = 6;

  @override
  List<String> build() => const ['Burger', 'Sandwich', 'Pizza', 'Sushi'];

  /*
   * add - moves an existing keyword to the front (case-insensitive).
   **/
  void add(String keyword) {
    final value = keyword.trim();
    if (value.isEmpty) return;
    final rest = state.where((k) => k.toLowerCase() != value.toLowerCase());
    state = [value, ...rest].take(maxItems).toList();
  }

  void remove(String keyword) =>
      state = [for (final k in state) if (k != keyword) k];
}
