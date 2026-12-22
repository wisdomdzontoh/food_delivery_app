/*
 * storage_keys.dart - every key written to on-device key-value storage.
 * One list makes clashes and typos visible, and feeds the cache
 * allow-list in main.dart.
 **/

/*
 * StorageKeys - key constants and the set of all of them.
 **/
abstract final class StorageKeys {
  static const String onboardingCompleted = 'onboarding_completed';

  static const Set<String> all = {onboardingCompleted};
}
