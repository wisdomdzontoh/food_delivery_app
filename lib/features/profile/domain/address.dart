/*
 * address.dart - a saved delivery address.
 **/

/*
 * AddressLabel - the Home / Work / Other choice.
 **/
enum AddressLabel {
  home('Home'),
  work('Work'),
  other('Other');

  const AddressLabel(this.title);

  final String title;
}

/*
 * Address - immutable. [latitude]/[longitude] come from the map pin
 * on Add New Address and let the courier find the door.
 **/
class Address {
  const Address({
    required this.id,
    required this.label,
    required this.line,
    this.street = '',
    this.postCode = '',
    this.apartment = '',
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final AddressLabel label;
  final String line;
  final String street;
  final String postCode;
  final String apartment;
  final double latitude;
  final double longitude;

  /*
   * copyWith - used when editing an existing address.
   **/
  Address copyWith({
    AddressLabel? label,
    String? line,
    String? street,
    String? postCode,
    String? apartment,
    double? latitude,
    double? longitude,
  }) {
    return Address(
      id: id,
      label: label ?? this.label,
      line: line ?? this.line,
      street: street ?? this.street,
      postCode: postCode ?? this.postCode,
      apartment: apartment ?? this.apartment,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
