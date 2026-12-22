/*
 * profile_providers.dart - profile and address state for the UI.
 * Long-lived data (profile, address list) lives in AsyncNotifiers;
 * one-off writes (save, delete) are AsyncActionNotifiers so each form
 * gets its own loading/error state.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/auth/data/supabase_auth_repository.dart';
import 'package:food_delivery_app/features/auth/presentation/providers/session_provider.dart';
import 'package:food_delivery_app/features/profile/data/supabase_profile_repository.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';

final profileProvider = AsyncNotifierProvider<ProfileController, UserProfile>(
  ProfileController.new,
);

final addressesProvider =
    AsyncNotifierProvider<AddressesController, List<Address>>(
      AddressesController.new,
    );

/*
 * selectedAddressIdProvider - the "DELIVER TO" choice (null = first).
 **/
final selectedAddressIdProvider =
    NotifierProvider<SelectedAddressId, String?>(SelectedAddressId.new);

/*
 * selectedAddressProvider - resolves the id against the loaded list.
 **/
final selectedAddressProvider = Provider<Address?>((ref) {
  final addresses = ref.watch(addressesProvider).value ?? const [];
  if (addresses.isEmpty) return null;
  final id = ref.watch(selectedAddressIdProvider);
  return addresses.firstWhere((a) => a.id == id, orElse: () => addresses.first);
});

final saveProfileProvider =
    AsyncNotifierProvider.autoDispose<SaveProfileController, void>(
      SaveProfileController.new,
    );

final saveAddressProvider =
    AsyncNotifierProvider.autoDispose<SaveAddressController, void>(
      SaveAddressController.new,
    );

final signOutProvider =
    AsyncNotifierProvider.autoDispose<SignOutController, void>(
      SignOutController.new,
    );

final deleteAccountProvider =
    AsyncNotifierProvider.autoDispose<DeleteAccountController, void>(
      DeleteAccountController.new,
    );

/*
 * ProfileController - loads once; [replace] stores a saved copy.
 **/
class ProfileController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() {
    ref.watch(sessionUserIdProvider); // reload for each account
    return ref.read(profileRepositoryProvider).fetchProfile();
  }

  void replace(UserProfile profile) => state = AsyncData(profile);
}

/*
 * AddressesController - the saved address list.
 **/
class AddressesController extends AsyncNotifier<List<Address>> {
  @override
  Future<List<Address>> build() {
    ref.watch(sessionUserIdProvider);
    return ref.read(profileRepositoryProvider).fetchAddresses();
  }

  void replace(List<Address> addresses) => state = AsyncData(addresses);

  /*
   * delete - optimistic: removes from the screen at once, restores
   * the old list if the server call fails.
   **/
  Future<void> delete(String id) async {
    final previous = state.value ?? const [];
    state = AsyncData([for (final a in previous) if (a.id != id) a]);
    try {
      replace(await ref.read(profileRepositoryProvider).deleteAddress(id));
    } catch (error, stack) {
      state = AsyncData(previous);
      Error.throwWithStackTrace(error, stack);
    }
  }
}

/*
 * SelectedAddressId - plain sync state.
 **/
class SelectedAddressId extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(sessionUserIdProvider);
    return null;
  }

  void select(String id) => state = id;
}

/*
 * SaveProfileController - Edit Profile's SAVE button.
 **/
class SaveProfileController extends AsyncActionNotifier {
  Future<bool> save(UserProfile profile) => run(() async {
    // Read dependencies before awaiting: this provider may be disposed
    // (screen closed) by the time the server answers.
    final profiles = ref.read(profileProvider.notifier);
    final saved = await ref
        .read(profileRepositoryProvider)
        .updateProfile(profile);
    profiles.replace(saved);
  });
}

/*
 * SaveAddressController - Add New Address's SAVE LOCATION button.
 **/
class SaveAddressController extends AsyncActionNotifier {
  Future<bool> save(Address address) => run(() async {
    final addresses = ref.read(addressesProvider.notifier);
    final list = await ref
        .read(profileRepositoryProvider)
        .saveAddress(address);
    addresses.replace(list);
  });
}

/*
 * SignOutController - Log Out row.
 **/
class SignOutController extends AsyncActionNotifier {
  Future<bool> signOut() =>
      run(() => ref.read(authRepositoryProvider).signOut());
}

/*
 * DeleteAccountController - Settings > Delete account.
 **/
class DeleteAccountController extends AsyncActionNotifier {
  Future<bool> deleteAccount() =>
      run(() => ref.read(authRepositoryProvider).deleteAccount());
}
