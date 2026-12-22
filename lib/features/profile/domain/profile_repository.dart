/*
 * profile_repository.dart - contract for the user's profile and
 * saved addresses (backend-agnostic).
 **/
import 'package:food_delivery_app/features/profile/domain/address.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';

/*
 * ProfileRepository - throws AppException subclasses on failure.
 **/
abstract interface class ProfileRepository {
  Future<UserProfile> fetchProfile();

  Future<UserProfile> updateProfile(UserProfile profile);

  Future<List<Address>> fetchAddresses();

  // Inserts when the id is new, replaces otherwise. Returns the list.
  Future<List<Address>> saveAddress(Address address);

  Future<List<Address>> deleteAddress(String id);

  Future<void> signOut();
}
