/*
 * onboarding_repository.dart - contract for remembering onboarding.
 * The UI depends on this interface, not on SharedPreferences, so the
 * storage can change (or be faked in tests) without touching screens.
 **/

/*
 * OnboardingRepository - `abstract interface` = may only be implemented,
 * never extended; it describes *what*, implementations decide *how*.
 **/
abstract interface class OnboardingRepository {
  /*
   * isCompleted - true once the user has finished or skipped onboarding.
   **/
  bool get isCompleted;

  /*
   * markCompleted - persist that onboarding is done.
   **/
  Future<void> markCompleted();
}
