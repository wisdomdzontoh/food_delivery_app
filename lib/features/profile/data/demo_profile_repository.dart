/*
 * demo_profile_repository.dart - in-memory ProfileRepository.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/constants/app_durations.dart';
import 'package:food_delivery_app/core/utils/image_urls.dart';
import 'package:food_delivery_app/features/profile/domain/address.dart';
import 'package:food_delivery_app/features/profile/domain/profile_repository.dart';
import 'package:food_delivery_app/features/profile/domain/user_profile.dart';

/*
 * profileRepositoryProvider - replace with the API implementation.
 **/
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => DemoProfileRepository(),
);

/*
 * DemoProfileRepository - starts with the Figma sample user.
 **/
class DemoProfileRepository implements ProfileRepository {
  DemoProfileRepository({
    this.readDelay = AppDurations.demoReadDelay,
    this.writeDelay = AppDurations.demoNetworkDelay,
  });

  final Duration readDelay;
  final Duration writeDelay;

  UserProfile _profile = UserProfile(
    fullName: 'Vishal Khadok',
    email: 'hello@halallab.co',
    phone: '408-841-0926',
    bio: 'I love fast food',
    avatarUrl: ImageUrls.unsplash(
      'photo-1775196610640-5e70ef38f846',
      width: 400,
    ),
  );

  List<Address> _addresses = const [
    Address(
      id: 'home',
      label: AddressLabel.home,
      line: '2464 Royal Ln. Mesa, New Jersey 45463',
      street: 'Royal Ln.',
      postCode: '45463',
      latitude: 40.0583,
      longitude: -74.4057,
    ),
    Address(
      id: 'work',
      label: AddressLabel.work,
      line: '3891 Ranchview Dr. Richardson, California 62639',
      street: 'Ranchview Dr.',
      postCode: '62639',
      latitude: 32.9483,
      longitude: -96.7299,
    ),
  ];

  @override
  Future<UserProfile> fetchProfile() async {
    await Future<void>.delayed(readDelay);
    return _profile;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await Future<void>.delayed(writeDelay);
    return _profile = profile;
  }

  @override
  Future<List<Address>> fetchAddresses() async {
    await Future<void>.delayed(readDelay);
    return _addresses;
  }

  @override
  Future<List<Address>> saveAddress(Address address) async {
    await Future<void>.delayed(writeDelay);
    final exists = _addresses.any((a) => a.id == address.id);
    _addresses = exists
        ? [for (final a in _addresses) a.id == address.id ? address : a]
        : [..._addresses, address];
    return _addresses;
  }

  @override
  Future<List<Address>> deleteAddress(String id) async {
    await Future<void>.delayed(readDelay);
    _addresses = [for (final a in _addresses) if (a.id != id) a];
    return _addresses;
  }

  @override
  Future<void> signOut() => Future<void>.delayed(readDelay);
}
