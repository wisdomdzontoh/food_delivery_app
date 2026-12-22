/*
 * user_profile.dart - the signed-in user's editable details.
 **/

/*
 * UserProfile - immutable; edits produce a new value via copyWith.
 **/
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.bio,
    required this.avatarUrl,
  });

  final String fullName;
  final String email;
  final String phone;
  final String bio;
  final String avatarUrl;

  // "Vishal Khadok" -> "Vishal", for the Home greeting.
  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  /*
   * copyWith - fields left null keep their current value.
   **/
  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? bio,
    String? avatarUrl,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
