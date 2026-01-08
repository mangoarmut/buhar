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

abstract class Store implements _i1.SerializableModel {
  Store._({
    this.id,
    required this.name,
    required this.domain,
    this.logoUrl,
    this.themeConfig,
    bool? isActive,
    DateTime? createdAt,
  }) : isActive = isActive ?? true,
       createdAt = createdAt ?? DateTime.now();

  factory Store({
    int? id,
    required String name,
    required String domain,
    String? logoUrl,
    String? themeConfig,
    bool? isActive,
    DateTime? createdAt,
  }) = _StoreImpl;

  factory Store.fromJson(Map<String, dynamic> jsonSerialization) {
    return Store(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      domain: jsonSerialization['domain'] as String,
      logoUrl: jsonSerialization['logoUrl'] as String?,
      themeConfig: jsonSerialization['themeConfig'] as String?,
      isActive: jsonSerialization['isActive'] as bool,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String domain;

  String? logoUrl;

  String? themeConfig;

  bool isActive;

  DateTime createdAt;

  /// Returns a shallow copy of this [Store]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Store copyWith({
    int? id,
    String? name,
    String? domain,
    String? logoUrl,
    String? themeConfig,
    bool? isActive,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Store',
      if (id != null) 'id': id,
      'name': name,
      'domain': domain,
      if (logoUrl != null) 'logoUrl': logoUrl,
      if (themeConfig != null) 'themeConfig': themeConfig,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoreImpl extends Store {
  _StoreImpl({
    int? id,
    required String name,
    required String domain,
    String? logoUrl,
    String? themeConfig,
    bool? isActive,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         domain: domain,
         logoUrl: logoUrl,
         themeConfig: themeConfig,
         isActive: isActive,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Store]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Store copyWith({
    Object? id = _Undefined,
    String? name,
    String? domain,
    Object? logoUrl = _Undefined,
    Object? themeConfig = _Undefined,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Store(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      domain: domain ?? this.domain,
      logoUrl: logoUrl is String? ? logoUrl : this.logoUrl,
      themeConfig: themeConfig is String? ? themeConfig : this.themeConfig,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
