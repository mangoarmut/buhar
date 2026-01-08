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

abstract class StoreSettings implements _i1.SerializableModel {
  StoreSettings._({
    this.id,
    required this.storeId,
    this.googleAuthConfig,
    this.paymentConfig,
    this.mailConfig,
    this.storageConfig,
    this.notificationConfig,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory StoreSettings({
    int? id,
    required int storeId,
    String? googleAuthConfig,
    String? paymentConfig,
    String? mailConfig,
    String? storageConfig,
    String? notificationConfig,
    DateTime? updatedAt,
  }) = _StoreSettingsImpl;

  factory StoreSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoreSettings(
      id: jsonSerialization['id'] as int?,
      storeId: jsonSerialization['storeId'] as int,
      googleAuthConfig: jsonSerialization['googleAuthConfig'] as String?,
      paymentConfig: jsonSerialization['paymentConfig'] as String?,
      mailConfig: jsonSerialization['mailConfig'] as String?,
      storageConfig: jsonSerialization['storageConfig'] as String?,
      notificationConfig: jsonSerialization['notificationConfig'] as String?,
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int storeId;

  String? googleAuthConfig;

  String? paymentConfig;

  String? mailConfig;

  String? storageConfig;

  String? notificationConfig;

  DateTime updatedAt;

  /// Returns a shallow copy of this [StoreSettings]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StoreSettings copyWith({
    int? id,
    int? storeId,
    String? googleAuthConfig,
    String? paymentConfig,
    String? mailConfig,
    String? storageConfig,
    String? notificationConfig,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoreSettings',
      if (id != null) 'id': id,
      'storeId': storeId,
      if (googleAuthConfig != null) 'googleAuthConfig': googleAuthConfig,
      if (paymentConfig != null) 'paymentConfig': paymentConfig,
      if (mailConfig != null) 'mailConfig': mailConfig,
      if (storageConfig != null) 'storageConfig': storageConfig,
      if (notificationConfig != null) 'notificationConfig': notificationConfig,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoreSettingsImpl extends StoreSettings {
  _StoreSettingsImpl({
    int? id,
    required int storeId,
    String? googleAuthConfig,
    String? paymentConfig,
    String? mailConfig,
    String? storageConfig,
    String? notificationConfig,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         storeId: storeId,
         googleAuthConfig: googleAuthConfig,
         paymentConfig: paymentConfig,
         mailConfig: mailConfig,
         storageConfig: storageConfig,
         notificationConfig: notificationConfig,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [StoreSettings]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StoreSettings copyWith({
    Object? id = _Undefined,
    int? storeId,
    Object? googleAuthConfig = _Undefined,
    Object? paymentConfig = _Undefined,
    Object? mailConfig = _Undefined,
    Object? storageConfig = _Undefined,
    Object? notificationConfig = _Undefined,
    DateTime? updatedAt,
  }) {
    return StoreSettings(
      id: id is int? ? id : this.id,
      storeId: storeId ?? this.storeId,
      googleAuthConfig: googleAuthConfig is String?
          ? googleAuthConfig
          : this.googleAuthConfig,
      paymentConfig: paymentConfig is String?
          ? paymentConfig
          : this.paymentConfig,
      mailConfig: mailConfig is String? ? mailConfig : this.mailConfig,
      storageConfig: storageConfig is String?
          ? storageConfig
          : this.storageConfig,
      notificationConfig: notificationConfig is String?
          ? notificationConfig
          : this.notificationConfig,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
