/*
 * supabase_profile_repository.dart - public.profiles + addresses.
 * The profile row is created by the on_auth_user_created trigger.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_config.dart';
import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/core/errors/app_exception.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';
import 'package:food_delivery_app/features/profile/domain/profile_repository.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);

/*
 * SupabaseProfileRepository - email lives in auth.users, the rest in
 * public.profiles.
 **/
class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  User get _user {
    final user = _client.auth.currentUser;
    if (user == null) throw const AppException('Please log in again.');
    return user;
  }

  @override
  Future<UserProfile> fetchProfile() => supabaseGuard(() async {
    final user = _user;
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();
    return _profile(row, user.email ?? '');
  });

  /*
   * updateProfile - a changed email goes through Supabase Auth, which
   * emails a confirmation link; until it is confirmed the old email
   * stays on the account (and is what we return).
   **/
  @override
  Future<UserProfile> updateProfile(UserProfile profile) =>
      supabaseGuard(() async {
        final user = _user;
        final email = profile.email.trim();
        if (email.isNotEmpty && email != user.email) {
          await _client.auth.updateUser(
            UserAttributes(email: email),
            emailRedirectTo: SupabaseConfig.authCallbackRedirect,
          );
        }
        final row = await _client
            .from('profiles')
            .update({
              'full_name': profile.fullName.trim(),
              'phone': profile.phone.trim(),
              'bio': profile.bio.trim(),
              'avatar_url': profile.avatarUrl,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('id', user.id)
            .select()
            .single();
        return _profile(row, user.email ?? '');
      });

  @override
  Future<List<Address>> fetchAddresses() => supabaseGuard(_addresses);

  @override
  Future<List<Address>> saveAddress(Address address) =>
      supabaseGuard(() async {
        await _client.from('addresses').upsert({
          'id': address.id,
          'label': address.label.name,
          'line': address.line,
          'street': address.street,
          'post_code': address.postCode,
          'apartment': address.apartment,
          'latitude': address.latitude,
          'longitude': address.longitude,
        });
        return _addresses();
      });

  @override
  Future<List<Address>> deleteAddress(String id) => supabaseGuard(() async {
    await _client.from('addresses').delete().eq('id', id);
    return _addresses();
  });

  Future<List<Address>> _addresses() async {
    final rows = await _client.from('addresses').select().order('created_at');
    return rows.map(addressFromRow).toList();
  }

  static UserProfile _profile(Map<String, dynamic> row, String email) =>
      UserProfile(
        fullName: row['full_name'] as String,
        email: email,
        phone: row['phone'] as String,
        bio: row['bio'] as String,
        avatarUrl: row['avatar_url'] as String,
      );

  /*
   * addressFromRow - also used for the address snapshot on orders.
   **/
  static Address addressFromRow(Map<String, dynamic> row) => Address(
    id: row['id'] as String,
    label: AddressLabel.values.firstWhere(
      (l) => l.name == row['label'],
      orElse: () => AddressLabel.other,
    ),
    line: row['line'] as String,
    street: row['street'] as String? ?? '',
    postCode: row['post_code'] as String? ?? '',
    apartment: row['apartment'] as String? ?? '',
    latitude: (row['latitude'] as num).toDouble(),
    longitude: (row['longitude'] as num).toDouble(),
  );
}
