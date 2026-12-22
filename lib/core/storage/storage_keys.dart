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
  static const String pushNotifications = 'settings_push_notifications';
  static const String orderUpdates = 'settings_order_updates';
  static const String promoEmails = 'settings_promo_emails';
  static const String language = 'settings_language';
  static const String rememberMe = 'auth_remember_me';
  static const String awaitingEmailConfirmation = 'auth_awaiting_confirmation';

  static const Set<String> all = {
    onboardingCompleted,
    pushNotifications,
    orderUpdates,
    promoEmails,
    language,
    rememberMe,
    awaitingEmailConfirmation,
  };
}
