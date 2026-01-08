/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class Profile implements _i1.SerializableModel {
  Profile._({
    this.id,
    required this.userInfoId,
    this.firstName,
    this.lastName,
    this.phone,
    this.address,
    this.city,
    this.postalCode,
    this.country,
    this.storeId,
  });

  factory Profile({
    int? id,
    required int userInfoId,
    String? firstName,
    String? lastName,
    String? phone,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    int? storeId,
  }) = _ProfileImpl;

  factory Profile.fromJson(Map<String, dynamic> jsonSerialization) {
    return Profile(
      id: jsonSerialization['id'] as int?,
      userInfoId: jsonSerialization['userInfoId'] as int,
      firstName: jsonSerialization['firstName'] as String?,
      lastName: jsonSerialization['lastName'] as String?,
      phone: jsonSerialization['phone'] as String?,
      address: jsonSerialization['address'] as String?,
      city: jsonSerialization['city'] as String?,
      postalCode: jsonSerialization['postalCode'] as String?,
      country: jsonSerialization['country'] as String?,
      storeId: jsonSerialization['storeId'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int userInfoId;

  String? firstName;

  String? lastName;

  String? phone;

  String? address;

  String? city;

  String? postalCode;

  String? country;

  int? storeId;

  /// Returns a shallow copy of this [Profile]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Profile copyWith({
    int? id,
    int? userInfoId,
    String? firstName,
    String? lastName,
    String? phone,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    int? storeId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Profile',
      if (id != null) 'id': id,
      'userInfoId': userInfoId,
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (postalCode != null) 'postalCode': postalCode,
      if (country != null) 'country': country,
      if (storeId != null) 'storeId': storeId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProfileImpl extends Profile {
  _ProfileImpl({
    int? id,
    required int userInfoId,
    String? firstName,
    String? lastName,
    String? phone,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    int? storeId,
  }) : super._(
         id: id,
         userInfoId: userInfoId,
         firstName: firstName,
         lastName: lastName,
         phone: phone,
         address: address,
         city: city,
         postalCode: postalCode,
         country: country,
         storeId: storeId,
       );

  /// Returns a shallow copy of this [Profile]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Profile copyWith({
    Object? id = _Undefined,
    int? userInfoId,
    Object? firstName = _Undefined,
    Object? lastName = _Undefined,
    Object? phone = _Undefined,
    Object? address = _Undefined,
    Object? city = _Undefined,
    Object? postalCode = _Undefined,
    Object? country = _Undefined,
    Object? storeId = _Undefined,
  }) {
    return Profile(
      id: id is int? ? id : this.id,
      userInfoId: userInfoId ?? this.userInfoId,
      firstName: firstName is String? ? firstName : this.firstName,
      lastName: lastName is String? ? lastName : this.lastName,
      phone: phone is String? ? phone : this.phone,
      address: address is String? ? address : this.address,
      city: city is String? ? city : this.city,
      postalCode: postalCode is String? ? postalCode : this.postalCode,
      country: country is String? ? country : this.country,
      storeId: storeId is int? ? storeId : this.storeId,
    );
  }
}
