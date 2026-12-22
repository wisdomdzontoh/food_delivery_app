/*
 * supabase_config.dart - project URL and public key, injected at build
 * time:  --dart-define-from-file=env/supabase.json
 * The anon/publishable key is safe to ship (RLS protects the data);
 * the service_role key must NEVER be put in the app.
 **/

/*
 * SupabaseConfig - compile-time constants (empty when not provided).
 **/
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /*
   * Password reset: free projects can't edit email templates without
   * custom SMTP, so the default email (a link) is used. The link opens
   * the app via this URL (add it under Auth > URL Configuration >
   * Redirect URLs). Once custom SMTP is set up and the template sends
   * {{ .Token }}, add "PASSWORD_RESET_WITH_CODE": true to the env file
   * to use the 6-digit code screen instead.
   **/
  /*
   * authCallbackRedirect - where "confirm your email" (sign-up and
   * email change) links send the user: back into the app, signed in.
   * Also add it under Auth > URL Configuration > Redirect URLs.
   **/
  static const String authCallbackRedirect =
      'com.wisdomdzontoh.foodapp://login-callback';

  static const String passwordResetRedirect =
      'com.wisdomdzontoh.foodapp://reset-password';
  static const bool passwordResetWithCode = bool.fromEnvironment(
    'PASSWORD_RESET_WITH_CODE',
  );
}
