/*
 * supabase_providers.dart - the shared Supabase client.
 * Repositories read it through this provider (not Supabase.instance
 * directly) so tests can run without a network.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/*
 * supabaseClientProvider - valid after Supabase.initialize in main().
 **/
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);
