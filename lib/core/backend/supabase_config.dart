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
}
