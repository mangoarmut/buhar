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
import 'shop_order.dart' as _i2;
import 'product.dart' as _i3;
import 'product_variant.dart' as _i4;
import 'package:buhar_server_client/src/protocol/protocol.dart' as _i5;

abstract class ShopOrderItem implements _i1.SerializableModel {
  ShopOrderItem._({
    this.id,
    required this.orderId,
    this.order,
    required this.productId,
    this.product,
    required this.productVariantId,
    this.productVariant,
    required this.productName,
    this.variantName,
    int? quantity,
    required this.unitPrice,
    required this.totalPrice,
    DateTime? createdAt,
  }) : quantity = quantity ?? 1,
       createdAt = createdAt ?? DateTime.now();

  factory ShopOrderItem({
    int? id,
    required int orderId,
    _i2.ShopOrder? order,
    required int productId,
    _i3.Product? product,
    required int productVariantId,
    _i4.ProductVariant? productVariant,
    required String productName,
    String? variantName,
    int? quantity,
    required double unitPrice,
    required double totalPrice,
    DateTime? createdAt,
  }) = _ShopOrderItemImpl;

  factory ShopOrderItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShopOrderItem(
      id: jsonSerialization['id'] as int?,
      orderId: jsonSerialization['orderId'] as int,
      order: jsonSerialization['order'] == null
          ? null
          : _i5.Protocol().deserialize<_i2.ShopOrder>(
              jsonSerialization['order'],
            ),
      productId: jsonSerialization['productId'] as int,
      product: jsonSerialization['product'] == null
          ? null
          : _i5.Protocol().deserialize<_i3.Product>(
              jsonSerialization['product'],
            ),
      productVariantId: jsonSerialization['productVariantId'] as int,
      productVariant: jsonSerialization['productVariant'] == null
          ? null
          : _i5.Protocol().deserialize<_i4.ProductVariant>(
              jsonSerialization['productVariant'],
            ),
      productName: jsonSerialization['productName'] as String,
      variantName: jsonSerialization['variantName'] as String?,
      quantity: jsonSerialization['quantity'] as int,
      unitPrice: (jsonSerialization['unitPrice'] as num).toDouble(),
      totalPrice: (jsonSerialization['totalPrice'] as num).toDouble(),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int orderId;

  _i2.ShopOrder? order;

  int productId;

  _i3.Product? product;

  int productVariantId;

  _i4.ProductVariant? productVariant;

  String productName;

  String? variantName;

  int quantity;

  double unitPrice;

  double totalPrice;

  DateTime createdAt;

  /// Returns a shallow copy of this [ShopOrderItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ShopOrderItem copyWith({
    int? id,
    int? orderId,
    _i2.ShopOrder? order,
    int? productId,
    _i3.Product? product,
    int? productVariantId,
    _i4.ProductVariant? productVariant,
    String? productName,
    String? variantName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShopOrderItem',
      if (id != null) 'id': id,
      'orderId': orderId,
      if (order != null) 'order': order?.toJson(),
      'productId': productId,
      if (product != null) 'product': product?.toJson(),
      'productVariantId': productVariantId,
      if (productVariant != null) 'productVariant': productVariant?.toJson(),
      'productName': productName,
      if (variantName != null) 'variantName': variantName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShopOrderItemImpl extends ShopOrderItem {
  _ShopOrderItemImpl({
    int? id,
    required int orderId,
    _i2.ShopOrder? order,
    required int productId,
    _i3.Product? product,
    required int productVariantId,
    _i4.ProductVariant? productVariant,
    required String productName,
    String? variantName,
    int? quantity,
    required double unitPrice,
    required double totalPrice,
    DateTime? createdAt,
  }) : super._(
         id: id,
         orderId: orderId,
         order: order,
         productId: productId,
         product: product,
         productVariantId: productVariantId,
         productVariant: productVariant,
         productName: productName,
         variantName: variantName,
         quantity: quantity,
         unitPrice: unitPrice,
         totalPrice: totalPrice,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ShopOrderItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ShopOrderItem copyWith({
    Object? id = _Undefined,
    int? orderId,
    Object? order = _Undefined,
    int? productId,
    Object? product = _Undefined,
    int? productVariantId,
    Object? productVariant = _Undefined,
    String? productName,
    Object? variantName = _Undefined,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    DateTime? createdAt,
  }) {
    return ShopOrderItem(
      id: id is int? ? id : this.id,
      orderId: orderId ?? this.orderId,
      order: order is _i2.ShopOrder? ? order : this.order?.copyWith(),
      productId: productId ?? this.productId,
      product: product is _i3.Product? ? product : this.product?.copyWith(),
      productVariantId: productVariantId ?? this.productVariantId,
      productVariant: productVariant is _i4.ProductVariant?
          ? productVariant
          : this.productVariant?.copyWith(),
      productName: productName ?? this.productName,
      variantName: variantName is String? ? variantName : this.variantName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
