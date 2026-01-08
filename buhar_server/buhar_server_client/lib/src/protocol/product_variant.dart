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
import 'stock_status.dart' as _i2;
import 'product.dart' as _i3;
import 'package:buhar_server_client/src/protocol/protocol.dart' as _i4;

abstract class ProductVariant implements _i1.SerializableModel {
  ProductVariant._({
    this.id,
    required this.productId,
    this.product,
    required this.name,
    required this.sku,
    this.price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    this.options,
    this.imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
  }) : stockQuantity = stockQuantity ?? 0,
       stockStatus = stockStatus ?? _i2.StockStatus.inStock,
       isActive = isActive ?? true,
       sortOrder = sortOrder ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory ProductVariant({
    int? id,
    required int productId,
    _i3.Product? product,
    required String name,
    required String sku,
    double? price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    String? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) = _ProductVariantImpl;

  factory ProductVariant.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductVariant(
      id: jsonSerialization['id'] as int?,
      productId: jsonSerialization['productId'] as int,
      product: jsonSerialization['product'] == null
          ? null
          : _i4.Protocol().deserialize<_i3.Product>(
              jsonSerialization['product'],
            ),
      name: jsonSerialization['name'] as String,
      sku: jsonSerialization['sku'] as String,
      price: (jsonSerialization['price'] as num?)?.toDouble(),
      stockQuantity: jsonSerialization['stockQuantity'] as int,
      stockStatus: _i2.StockStatus.fromJson(
        (jsonSerialization['stockStatus'] as String),
      ),
      options: jsonSerialization['options'] as String?,
      imageUrl: jsonSerialization['imageUrl'] as String?,
      isActive: jsonSerialization['isActive'] as bool,
      sortOrder: jsonSerialization['sortOrder'] as int,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      deletedAt: jsonSerialization['deletedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['deletedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int productId;

  _i3.Product? product;

  String name;

  String sku;

  double? price;

  int stockQuantity;

  _i2.StockStatus stockStatus;

  String? options;

  String? imageUrl;

  bool isActive;

  int sortOrder;

  DateTime createdAt;

  DateTime updatedAt;

  DateTime? deletedAt;

  /// Returns a shallow copy of this [ProductVariant]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ProductVariant copyWith({
    int? id,
    int? productId,
    _i3.Product? product,
    String? name,
    String? sku,
    double? price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    String? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductVariant',
      if (id != null) 'id': id,
      'productId': productId,
      if (product != null) 'product': product?.toJson(),
      'name': name,
      'sku': sku,
      if (price != null) 'price': price,
      'stockQuantity': stockQuantity,
      'stockStatus': stockStatus.toJson(),
      if (options != null) 'options': options,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductVariantImpl extends ProductVariant {
  _ProductVariantImpl({
    int? id,
    required int productId,
    _i3.Product? product,
    required String name,
    required String sku,
    double? price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    String? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) : super._(
         id: id,
         productId: productId,
         product: product,
         name: name,
         sku: sku,
         price: price,
         stockQuantity: stockQuantity,
         stockStatus: stockStatus,
         options: options,
         imageUrl: imageUrl,
         isActive: isActive,
         sortOrder: sortOrder,
         createdAt: createdAt,
         updatedAt: updatedAt,
         deletedAt: deletedAt,
       );

  /// Returns a shallow copy of this [ProductVariant]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ProductVariant copyWith({
    Object? id = _Undefined,
    int? productId,
    Object? product = _Undefined,
    String? name,
    String? sku,
    Object? price = _Undefined,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    Object? options = _Undefined,
    Object? imageUrl = _Undefined,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? deletedAt = _Undefined,
  }) {
    return ProductVariant(
      id: id is int? ? id : this.id,
      productId: productId ?? this.productId,
      product: product is _i3.Product? ? product : this.product?.copyWith(),
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price is double? ? price : this.price,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      stockStatus: stockStatus ?? this.stockStatus,
      options: options is String? ? options : this.options,
      imageUrl: imageUrl is String? ? imageUrl : this.imageUrl,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt is DateTime? ? deletedAt : this.deletedAt,
    );
  }
}
