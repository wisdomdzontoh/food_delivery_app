/*
 * favourites_repository.dart - the signed-in user's hearted dishes.
 **/

/*
 * FavouritesRepository - throws AppException on failure.
 **/
abstract interface class FavouritesRepository {
  Future<Set<String>> fetchIds();

  Future<void> add(String foodId);

  Future<void> remove(String foodId);
}

/*
 * MemoryFavouritesRepository - in-memory version for tests.
 **/
class MemoryFavouritesRepository implements FavouritesRepository {
  MemoryFavouritesRepository([Set<String>? initial]) : ids = {...?initial};

  final Set<String> ids;

  @override
  Future<Set<String>> fetchIds() async => {...ids};

  @override
  Future<void> add(String foodId) async => ids.add(foodId);

  @override
  Future<void> remove(String foodId) async => ids.remove(foodId);
}
